import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/study_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/study_models.dart';

const int aiMaxFileBytes = 10 * 1024 * 1024; // 10 MB
const int aiMaxExtractedChars = 14500;
const List<String> aiAllowedExtensions = [
  'txt',
  'md',
  'docx',
  'pdf',
  'csv',
  'json',
];

class AiFileException implements Exception {
  const AiFileException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AiUploadedFile {
  const AiUploadedFile({
    required this.name,
    required this.extension,
    required this.sizeBytes,
    required this.extractedText,
    this.wasTruncated = false,
  });

  final String name;
  final String extension;
  final int sizeBytes;
  final String extractedText;
  final bool wasTruncated;

  String get displayTitle {
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final clean = base.trim();
    if (clean.isEmpty) return 'Tài liệu tải lên';
    return clean.length > 120 ? clean.substring(0, 120) : clean;
  }

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }

  String get previewSnippet {
    final compact = extractedText.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (compact.length <= 160) return compact;
    return '${compact.substring(0, 160)}…';
  }

  NoteModel toVirtualNote({String subjectName = 'Tài liệu tải lên'}) {
    return NoteModel(
      id: 'uploaded_file_${name.hashCode}',
      subjectId: '',
      subjectName: subjectName,
      title: displayTitle,
      content: extractedText,
      keyTakeaway: previewSnippet,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
  }
}

AiUploadedFile parseAiUploadedFile({
  required String fileName,
  required Uint8List bytes,
}) {
  if (bytes.isEmpty) {
    throw const AiFileException(
      'File không có nội dung văn bản để AI phân tích.',
    );
  }
  if (bytes.length > aiMaxFileBytes) {
    throw const AiFileException('File vượt quá dung lượng tối đa 10 MB.');
  }

  final dot = fileName.lastIndexOf('.');
  final ext = dot >= 0 && dot < fileName.length - 1
      ? fileName.substring(dot + 1).toLowerCase().trim()
      : 'txt';

  final String rawText;
  if (ext == 'docx') {
    rawText = _extractDocxText(bytes);
  } else if (ext == 'pdf') {
    rawText = _extractPdfText(bytes);
  } else {
    rawText = _extractPlainText(bytes);
  }

  final normalized = rawText
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  if (normalized.isEmpty) {
    throw AiFileException(
      ext == 'pdf'
          ? 'Không trích xuất được chữ từ file PDF này (có thể là PDF dạng ảnh scan hoặc bị mã hóa). Hãy thử file .txt, .md, .docx hoặc PDF có lớp chữ.'
          : 'File không có nội dung văn bản để AI phân tích.',
    );
  }

  final wasTruncated = normalized.length > aiMaxExtractedChars;
  final clipped = wasTruncated
      ? normalized.substring(0, aiMaxExtractedChars)
      : normalized;

  return AiUploadedFile(
    name: fileName,
    extension: ext,
    sizeBytes: bytes.length,
    extractedText: clipped,
    wasTruncated: wasTruncated,
  );
}

String _extractPlainText(Uint8List bytes) {
  var text = utf8.decode(bytes, allowMalformed: true);
  if (text.startsWith('\uFEFF')) {
    text = text.substring(1);
  }
  return text;
}

String _extractDocxText(Uint8List bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    final docEntry = archive.files
        .where((file) => file.name == 'word/document.xml' && file.isFile)
        .firstOrNull;
    if (docEntry == null) {
      throw const AiFileException('Không đọc được nội dung file Word (.docx).');
    }
    final xml = utf8.decode(docEntry.content as List<int>, allowMalformed: true);
    final withBreaks = xml
        .replaceAll(RegExp(r'</w:p>'), '\n')
        .replaceAll(RegExp(r'<w:br[^>]*/?>'), '\n')
        .replaceAll(RegExp(r'<w:tab[^>]*/?>'), '\t');
    final buffer = StringBuffer();
    final tokenRegex = RegExp(r'<w:t(?:\s[^>]*)?>([\s\S]*?)</w:t>|\n|\t');
    for (final match in tokenRegex.allMatches(withBreaks)) {
      final full = match.group(0)!;
      if (full == '\n' || full == '\t') {
        buffer.write(full);
      } else {
        buffer.write(_decodeXmlEntities(match.group(1) ?? ''));
      }
    }
    return buffer.toString();
  } on AiFileException {
    rethrow;
  } catch (_) {
    throw const AiFileException('Không đọc được nội dung file Word (.docx).');
  }
}

String _decodeXmlEntities(String input) {
  return input
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
        final code = int.tryParse(m.group(1)!, radix: 16);
        return code == null ? m.group(0)! : String.fromCharCode(code);
      })
      .replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
        final code = int.tryParse(m.group(1)!);
        return code == null ? m.group(0)! : String.fromCharCode(code);
      });
}

String _extractPdfText(Uint8List bytes) {
  final latin = latin1.decode(bytes, allowInvalid: true);
  final chunks = <String>[];
  final streamRegex = RegExp(r'stream\r?\n([\s\S]*?)\r?\nendstream');
  for (final match in streamRegex.allMatches(latin)) {
    final rawStream = match.group(1);
    if (rawStream == null || rawStream.isEmpty) continue;
    final streamBytes = Uint8List.fromList(latin1.encode(rawStream));
    String? decodedText;
    try {
      final inflated = ZLibDecoder().decodeBytes(streamBytes);
      decodedText = latin1.decode(inflated, allowInvalid: true);
    } catch (_) {
      decodedText = rawStream;
    }
    final extracted = _extractPdfTextOperators(decodedText);
    if (extracted.isNotEmpty) {
      chunks.add(extracted);
    }
  }

  if (chunks.isEmpty) {
    final fallback = _extractPdfTextOperators(latin);
    if (fallback.isNotEmpty) chunks.add(fallback);
  }
  return chunks.join('\n');
}

String _extractPdfTextOperators(String content) {
  final buffer = StringBuffer();
  final btBlocks = RegExp(r'BT([\s\S]*?)ET').allMatches(content);
  final tjRegex = RegExp(r'\(([^()\\]*(?:\\.[^()\\]*)*)\)\s*Tj');
  final tjArrayRegex = RegExp(r'\[([\s\S]*?)\]\s*TJ');
  final parenRegex = RegExp(r'\(([^()\\]*(?:\\.[^()\\]*)*)\)');

  for (final block in btBlocks) {
    final body = block.group(1) ?? '';
    final lineBuf = StringBuffer();
    for (final m in tjRegex.allMatches(body)) {
      lineBuf.write(_unescapePdfString(m.group(1) ?? ''));
    }
    for (final arr in tjArrayRegex.allMatches(body)) {
      for (final p in parenRegex.allMatches(arr.group(1) ?? '')) {
        lineBuf.write(_unescapePdfString(p.group(1) ?? ''));
      }
    }
    final line = lineBuf.toString().trim();
    if (line.isNotEmpty) {
      buffer.writeln(line);
    }
  }
  return buffer.toString();
}

String _unescapePdfString(String raw) {
  return raw
      .replaceAll(r'\n', '\n')
      .replaceAll(r'\r', '\r')
      .replaceAll(r'\t', '\t')
      .replaceAll(r'\(', '(')
      .replaceAll(r'\)', ')')
      .replaceAll(r'\\', r'\');
}

class AiFilePickerService {
  Future<AiUploadedFile?> pickDocument() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: aiAllowedExtensions,
    );
    if (picked == null) return null;
    final knownLength = picked.lengthSync();
    if (knownLength != null && knownLength > aiMaxFileBytes) {
      throw const AiFileException('File vượt quá dung lượng tối đa 10 MB.');
    }
    final bytes = await picked.readAsBytes();
    return parseAiUploadedFile(fileName: picked.name, bytes: bytes);
  }
}

final aiFilePickerProvider = Provider<AiFilePickerService>(
  (ref) => AiFilePickerService(),
);

class AiFileUploadCard extends StatelessWidget {
  const AiFileUploadCard({
    super.key,
    required this.file,
    required this.busy,
    required this.onPick,
    required this.onClear,
  });

  final AiUploadedFile? file;
  final bool busy;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cardBg = AppTheme.cardOf(context);
    final border = AppTheme.borderOf(context);
    final secondary = AppTheme.textSecondaryOf(context);
    final uploaded = file;

    if (uploaded == null) {
      return InkWell(
        key: const Key('ai_upload_file_card'),
        onTap: busy ? null : onPick,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryPurple.withValues(alpha: 0.45),
              width: 1.3,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.upload_file_rounded,
                  color: AppTheme.primaryPurple,
                  size: 28,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('Tải file tài liệu từ máy'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(
                  'Hỗ trợ .txt, .md, .docx, .pdf, .csv, .json (tối đa 10 MB)',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: secondary, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: busy ? null : onPick,
                icon: const Icon(Icons.folder_open_rounded, size: 18),
                label: Text(context.tr('Chọn file')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryPurple,
                  side: BorderSide(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const Key('ai_uploaded_file_summary'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentTeal.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentTeal.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_rounded,
                  color: AppTheme.accentTeal,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      uploaded.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${uploaded.formattedSize} • ${uploaded.extractedText.length} ${context.tr('ký tự')}',
                      style: TextStyle(color: secondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.tr('Đổi file'),
                onPressed: busy ? null : onPick,
                icon: const Icon(Icons.swap_horiz_rounded, size: 20),
              ),
              IconButton(
                tooltip: context.tr('Xóa file'),
                onPressed: busy ? null : onClear,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: AppTheme.accentRose,
                ),
              ),
            ],
          ),
          if (uploaded.wasTruncated) ...[
            const SizedBox(height: 6),
            Text(
              context.tr(
                'Tài liệu dài nên hệ thống tự động lấy 14.500 ký tự đầu để AI xử lý.',
              ),
              style: const TextStyle(
                color: AppTheme.accentAmber,
                fontSize: 11.5,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.bgOf(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: Text(
              uploaded.previewSnippet,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: secondary, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
