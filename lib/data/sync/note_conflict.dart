enum NoteSyncAction { writeOriginal, saveConflict, deleteOriginal, unchanged }

enum NoteResolutionDecision { apply, alreadyApplied, stale }

String? noteCloudVersion(Map<String, dynamic>? data) {
  if (data == null) return null;
  final version = data['edit_version'];
  // Notes uploaded by earlier builds only have the local edit timestamp.
  return version is String && version.isNotEmpty
      ? version
      : 'legacy:${data['updated_at_micros']}';
}

NoteResolutionDecision planNoteResolution({
  required String originalId,
  required String operationId,
  required String originalVersion,
  required String copyVersion,
  required Map<String, dynamic>? original,
  required Map<String, dynamic>? copy,
}) {
  if (copy == null && original?['resolution_id'] == operationId) {
    return NoteResolutionDecision.alreadyApplied;
  }
  if (originalId != copy?['conflict_of'] ||
      noteCloudVersion(original) != originalVersion ||
      noteCloudVersion(copy) != copyVersion) {
    return NoteResolutionDecision.stale;
  }
  return NoteResolutionDecision.apply;
}

NoteSyncAction planNoteSync({
  required String? baseVersion,
  required String? currentVersion,
  required String mutationId,
  required bool deleting,
}) {
  if (deleting) {
    return currentVersion != null && currentVersion == baseVersion
        ? NoteSyncAction.deleteOriginal
        : NoteSyncAction.unchanged;
  }
  if (currentVersion == mutationId) return NoteSyncAction.unchanged;
  return currentVersion == baseVersion
      ? NoteSyncAction.writeOriginal
      : NoteSyncAction.saveConflict;
}
