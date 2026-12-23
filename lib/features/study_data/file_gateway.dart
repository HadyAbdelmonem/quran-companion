/// File hand-off for study export/import (Phase 9, EX-01).
///
/// Android: Storage Access Framework via the
/// `quran_companion/files` MethodChannel (MainActivity) — the user
/// picks where the export goes / which file to import; no storage
/// permission is requested. Other platforms (iOS until a document
/// picker is device-verified, tests): the channel is absent and
/// the UI falls back to clipboard copy/paste, stated honestly.
library;

import 'package:flutter/services.dart';

const studyFilesChannel = MethodChannel('quran_companion/files');

abstract interface class StudyFileGateway {
  /// Save [content] to a user-chosen file. Returns false when the
  /// user cancelled; throws [MissingPluginException] when no
  /// native picker exists on this platform.
  Future<bool> saveTextFile(String suggestedName, String content);

  /// Read a user-chosen text file; null when cancelled.
  Future<String?> openTextFile();
}

class MethodChannelStudyFileGateway implements StudyFileGateway {
  const MethodChannelStudyFileGateway([this.channel = studyFilesChannel]);
  final MethodChannel channel;

  @override
  Future<bool> saveTextFile(String suggestedName, String content) async {
    final ok = await channel.invokeMethod<bool>('saveTextFile', {
      'name': suggestedName,
      'content': content,
    });
    return ok ?? false;
  }

  @override
  Future<String?> openTextFile() =>
      channel.invokeMethod<String>('openTextFile');
}
