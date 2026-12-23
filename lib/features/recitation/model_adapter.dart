/// Model adapter abstraction (§30 step 2): the app talks to this
/// interface only. Self-check works with no model installed (RC-01);
/// the engine is user-downloaded, pinned and SHA-256-verified (D-07,
/// RC-06); pronunciation/Tajweed is off by default (D-13, RC-07) and
/// the disclaimer is always shown (T-22).
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import 'recitation_models.dart';

/// D-13: pronunciation/Tajweed feedback flag — off in v1, and not a
/// user setting until separately validated (§9/§30).
const bool kPronunciationEnabled = false;

/// T-22/D-13 disclaimer shown on every recitation screen.
const String kRecitationDisclaimerAr =
    'نتيجة التسميع وسيلة تدريب تساعدك تراجع، ولا تغني أبدًا عن '
    'التعلّم والتصحيح على معلم مؤهل.';
const String kRecitationDisclaimerEn =
    'Recitation feedback is a practice aid to help you review; it '
    'never replaces learning and correction with a qualified teacher.';

enum ModelInstallState {
  /// No model: self-check only (T-24 state with size + download).
  notInstalled,

  /// User-initiated download in progress.
  downloading,

  /// Downloaded, hash-verified and registered.
  installed,

  /// Download/verification failed; nothing registered (RC-06).
  failed,
}

/// Pinned model manifest (D-07: pinned version + SHA-256, no auto
/// updates). Tilawa v3 lite tracker — the tier phones get — plus the
/// phoneme reference the SDK downloads with it. Sizes/hashes from
/// docs/phase0/TILAWA_FEASIBILITY.md §4 (model card, 23 Dec 2026);
/// full lite SHA-256 cross-checked against the same model card data
/// (prefix 532f6195… suffix …9533a in the feasibility report).
class ModelManifest {
  const ModelManifest();

  final String sdkPackage = 'tilawa_sdk';
  final String sdkVersion = '2.5.1';
  final String modelId = 'tilawa-v3-lite-c16-l256-int8';
  final String modelVersion = '1';
  final int modelBytes = 24869045;
  final String modelSha256 =
      '532f6195f75e4801ce4f99797de891debc5dc6bde27d9cfc4d9a8ab87409533a';
  final int referenceBytes = 8517268;
  final String licenseReference =
      'MIT (Tilawa code + v3 weights) + third-party notices; '
      'docs/phase0/TILAWA_FEASIBILITY.md §3';

  int get totalDownloadBytes => modelBytes + referenceBytes;
}

const ModelManifest kModelManifest = ModelManifest();

/// Verify a downloaded model file before registration (RC-06): wrong
/// size (interrupted download) or wrong SHA-256 → file deleted,
/// never registered. Returns true only for an exact match.
Future<bool> verifyModelFile(
  File file, {
  required int expectedBytes,
  required String expectedSha256,
}) async {
  if (!await file.exists()) return false;
  if (await file.length() != expectedBytes) {
    await file.delete();
    return false;
  }
  final digest = await sha256.bind(file.openRead()).first;
  if (digest.toString() != expectedSha256.toLowerCase()) {
    await file.delete();
    return false;
  }
  return true;
}

/// Registry of the installed model in `model_assets` (§39.3).
class ModelRegistry {
  ModelRegistry(this.db);
  final AppDatabase db;

  Future<ModelAsset?> installed() async {
    final rows = await (db.select(
      db.modelAssets,
    )..orderBy([(t) => OrderingTerm.desc(t.installedAt)])).get();
    return rows.firstOrNull;
  }

  Future<void> register({
    required String localPath,
    required String checksum,
    DateTime? now,
  }) async {
    await db.delete(db.modelAssets).go();
    await db
        .into(db.modelAssets)
        .insert(
          ModelAssetsCompanion.insert(
            modelName: kModelManifest.modelId,
            modelVersion: kModelManifest.modelVersion,
            localPath: localPath,
            checksum: checksum,
            licenseReference: kModelManifest.licenseReference,
            installedAt: now ?? DateTime.now(),
          ),
        );
  }

  /// Removing the model returns the app to self-check (RC-06/T-30):
  /// registration rows and any model files under [modelsDir] go.
  Future<void> remove({Directory? modelsDir}) async {
    await db.delete(db.modelAssets).go();
    if (modelsDir != null && await modelsDir.exists()) {
      await for (final entity in modelsDir.list(recursive: true)) {
        if (entity is File) await entity.delete();
      }
    }
  }
}

/// The engine behind the gates. Implementations must never upload
/// audio, never enable telemetry or problem reports, and must keep
/// pronunciation off while [kPronunciationEnabled] is false.
abstract interface class RecitationEngineAdapter {
  ModelInstallState get installState;
  String? get modelVersion;

  /// User-initiated model download (D-07). [onProgress] receives
  /// 0..1. Throws/returns failed state on integrity failure (RC-06).
  Future<ModelInstallState> downloadModel({
    void Function(double fraction)? onProgress,
  });

  /// Remove the model; self-check remains (RC-06).
  Future<void> removeModel();

  /// Analyse a finished recording against [range] on-device
  /// (D-14: after recording). Events are confidence-classified:
  /// low confidence is uncertain, never a mistake (RC-02).
  Future<List<SessionFlag>> analyze(File recording, PracticeRange range);
}

/// Deterministic mock adapter for tests (RC-02): returns scripted
/// raw observations classified through the same [classifyEngineEvent]
/// path production uses. Never wired into the shipped UI.
class MockRecitationAdapter implements RecitationEngineAdapter {
  MockRecitationAdapter(this.script, {this.installed = true});

  /// (errorClass, state, confidence, ayah, wordIndex, offsetMs)
  final List<(String, String, double, int, int?, int?)> script;
  bool installed;

  @override
  ModelInstallState get installState =>
      installed ? ModelInstallState.installed : ModelInstallState.notInstalled;

  @override
  String? get modelVersion => installed ? 'mock-1' : null;

  @override
  Future<ModelInstallState> downloadModel({
    void Function(double fraction)? onProgress,
  }) async {
    onProgress?.call(1);
    installed = true;
    return installState;
  }

  @override
  Future<void> removeModel() async => installed = false;

  @override
  Future<List<SessionFlag>> analyze(
    File recording,
    PracticeRange range,
  ) async => [
    for (final (cls, state, conf, ayah, word, offset) in script)
      classifyEngineEvent(
        errorClass: cls,
        state: state,
        confidence: conf,
        surah: range.surah,
        ayah: ayah,
        wordIndex: word,
        startOffsetMs: offset,
      ),
  ];
}
