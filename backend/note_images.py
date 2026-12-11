"""Authenticated attachment gateway for StudyMate."""
from __future__ import annotations

import hashlib
import io
import os
import re
import tempfile
import time
from pathlib import Path
from urllib.parse import quote

import cloudinary
import cloudinary.exceptions
import cloudinary.uploader
import cloudinary.utils
import httpx
from fastapi import Depends, FastAPI, HTTPException, Request, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from google.auth import exceptions as google_auth_exceptions
from google.auth.transport.requests import Request as GoogleRequest
from google.oauth2 import id_token
from PIL import Image, ImageOps, UnidentifiedImageError
from starlette.concurrency import run_in_threadpool

MAX_UPLOAD_BYTES = 8 * 1024 * 1024
Image.MAX_IMAGE_PIXELS = 16_000_000
VALID_ID = re.compile(r"[A-Za-z0-9_-]{1,100}\Z")
CLOUDINARY_FOLDER = "studymate/notes"
bearer = HTTPBearer(auto_error=False)

app = FastAPI()
raw_origins = os.getenv("ATTACHMENT_WEB_ORIGIN", "")
web_origins = [origin.strip() for origin in raw_origins.split(",") if origin.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=web_origins,
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_methods=["GET", "POST", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
)


@app.get("/healthz", include_in_schema=False)
def health() -> dict[str, str]:
    if not os.getenv("FIREBASE_PROJECT_ID"):
        raise HTTPException(503, "Image service is not configured")
    if not os.getenv("ATTACHMENT_TEST_DIR"):
        cloudinary_config()
    return {"status": "ok"}


def account(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
) -> tuple[str, str]:
    if credentials is None:
        raise HTTPException(401, "Sign in required")
    token = credentials.credentials
    project = os.environ["FIREBASE_PROJECT_ID"]
    emulator = os.getenv("FIREBASE_AUTH_EMULATOR_HOST")
    if emulator and (project != "demo-studymate" or not os.getenv("FIRESTORE_EMULATOR_HOST")):
        raise HTTPException(503, "Invalid local Firebase configuration")
    try:
        if emulator:
            response = httpx.post(
                f"http://{emulator}/identitytoolkit.googleapis.com/v1/accounts:lookup",
                params={"key": "demo-api-key"}, json={"idToken": token}, timeout=8,
            )
            response.raise_for_status()
            uid = response.json()["users"][0]["localId"]
        else:
            claims = id_token.verify_firebase_token(token, GoogleRequest(), audience=project)
            if claims.get("iss") != f"https://securetoken.google.com/{project}":
                raise ValueError("Wrong issuer")
            uid = claims["sub"]
        if not isinstance(uid, str) or not uid:
            raise ValueError("Missing UID")
    except (ValueError, KeyError, IndexError, httpx.HTTPStatusError, google_auth_exceptions.GoogleAuthError):
        raise HTTPException(401, "Invalid session") from None
    except httpx.RequestError:
        raise HTTPException(503, "Authentication unavailable") from None
    return uid, token


def require_note(note_id: str, identity: tuple[str, str]) -> None:
    uid, token = identity
    project = os.environ["FIREBASE_PROJECT_ID"]
    emulator = os.getenv("FIRESTORE_EMULATOR_HOST")
    host = f"http://{emulator}" if emulator else "https://firestore.googleapis.com"
    try:
        response = httpx.get(
            f"{host}/v1/projects/{project}/databases/(default)/documents/"
            f"users/{quote(uid, safe='')}/notes/{note_id}",
            headers={"Authorization": f"Bearer {token}"}, timeout=8,
        )
        if response.status_code in (403, 404):
            raise HTTPException(404, "Note not found")
        response.raise_for_status()
    except httpx.HTTPError:
        raise HTTPException(503, "Could not verify note ownership") from None


def image_key(uid: str, note_id: str, image_id: str) -> str:
    if not VALID_ID.fullmatch(note_id) or not VALID_ID.fullmatch(image_id):
        raise HTTPException(404, "Attachment not found")
    digest = hashlib.sha256(f"{uid}\0{note_id}\0{image_id}".encode()).hexdigest()
    return f"studymate_note_{digest}"


def normalize_image(contents: bytes) -> bytes:
    try:
        with Image.open(io.BytesIO(contents), formats=["JPEG", "PNG", "WEBP"]) as source:
            if source.width * source.height > Image.MAX_IMAGE_PIXELS:
                raise ValueError("Image is too large")
            source.thumbnail((1600, 1600))
            oriented = ImageOps.exif_transpose(source).convert("RGBA")
            image = Image.new("RGB", oriented.size, "white")
            image.paste(oriented, mask=oriented.getchannel("A"))
            result = io.BytesIO()
            image.save(result, format="JPEG", quality=88, optimize=True)
            return result.getvalue()
    except (UnidentifiedImageError, Image.DecompressionBombError, OSError, ValueError):
        raise HTTPException(415, "Select a JPEG, PNG or WebP image") from None


def local_path(key: str) -> Path | None:
    directory = os.getenv("ATTACHMENT_TEST_DIR")
    if not directory:
        return None
    if not (os.getenv("FIREBASE_AUTH_EMULATOR_HOST") and os.getenv("FIRESTORE_EMULATOR_HOST")):
        raise HTTPException(503, "The local image store requires Firebase Emulators")
    folder = Path(directory) / CLOUDINARY_FOLDER
    folder.mkdir(parents=True, exist_ok=True)
    return folder / f"{key}.jpg"


def cloudinary_config() -> None:
    cloud_name = os.getenv("CLOUDINARY_CLOUD_NAME")
    api_key = os.getenv("CLOUDINARY_API_KEY")
    api_secret = os.getenv("CLOUDINARY_API_SECRET")
    if not all((cloud_name, api_key, api_secret)):
        raise HTTPException(503, "Image storage is not configured")
    cloudinary.config(
        cloud_name=cloud_name, api_key=api_key, api_secret=api_secret, secure=True,
    )


def store_image(key: str, jpeg: bytes) -> None:
    path = local_path(key)
    if path:
        # Write atomically so a failed test upload cannot leave a partial image.
        with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as temporary:
            temporary.write(jpeg)
        try:
            os.link(temporary.name, path)
        except FileExistsError:
            pass
        finally:
            Path(temporary.name).unlink()
        return
    cloudinary_config()
    try:
        cloudinary.uploader.upload(
            io.BytesIO(jpeg), public_id=key, asset_folder=CLOUDINARY_FOLDER,
            resource_type="image", type="authenticated", overwrite=False,
            timeout=20,
        )
    except cloudinary.exceptions.Error:
        raise HTTPException(502, "Upload to image storage failed") from None


def download_image(key: str) -> bytes:
    path = local_path(key)
    if path:
        try:
            return path.read_bytes()
        except FileNotFoundError:
            raise HTTPException(404, "Attachment not found") from None
    cloudinary_config()
    url = cloudinary.utils.private_download_url(
        key, "jpg", resource_type="image", type="authenticated",
        expires_at=int(time.time()) + 60, attachment=False,
    )
    try:
        with httpx.stream("GET", url, timeout=15) as download:
            if download.status_code == 404:
                raise HTTPException(404, "Attachment not found")
            download.raise_for_status()
            contents = bytearray()
            for chunk in download.iter_bytes():
                contents.extend(chunk)
                if len(contents) > MAX_UPLOAD_BYTES:
                    raise HTTPException(502, "Unexpected image size")
            return bytes(contents)
    except httpx.HTTPError:
        raise HTTPException(502, "Image storage unavailable") from None


@app.put("/v1/notes/{note_id}/images/{image_id}", status_code=204)
async def upload(note_id: str, image_id: str, request: Request, identity=Depends(account)):
    key = image_key(identity[0], note_id, image_id)
    await run_in_threadpool(require_note, note_id, identity)
    contents = bytearray()
    async for chunk in request.stream():
        if len(contents) + len(chunk) > MAX_UPLOAD_BYTES:
            raise HTTPException(413, "Image exceeds the size limit")
        contents.extend(chunk)
    jpeg = await run_in_threadpool(normalize_image, bytes(contents))
    await run_in_threadpool(store_image, key, jpeg)
    return Response(status_code=204)


@app.get("/v1/notes/{note_id}/images/{image_id}")
def read(note_id: str, image_id: str, identity=Depends(account)):
    key = image_key(identity[0], note_id, image_id)
    require_note(note_id, identity)
    return Response(
        download_image(key), media_type="image/jpeg",
        headers={"Cache-Control": "private, no-store", "X-Content-Type-Options": "nosniff"},
    )


try:
    from .ai_routes import create_ai_router
except ImportError:
    from ai_routes import create_ai_router

app.include_router(create_ai_router(account))
