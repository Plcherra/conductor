import "dart:convert";
import "dart:math";
import "dart:typed_data";

import "package:file_picker/file_picker.dart";
import "package:image_picker/image_picker.dart";
import "package:supabase_flutter/supabase_flutter.dart";

import "../models/letter_explanation.dart";
import "elpis_supabase.dart";

class PickedLetter {
  const PickedLetter({
    required this.bytes,
    required this.mimeType,
    required this.extension,
  });

  final Uint8List bytes;
  final String mimeType;
  final String extension;
}

class LetterScanService {
  LetterScanService({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  static const bucket = "letter-scans";
  static const maxBytes = 10 * 1024 * 1024;

  final ImagePicker _imagePicker;

  Future<PickedLetter?> takePhoto() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 2400,
      preferredCameraDevice: CameraDevice.rear,
    );
    return _fromXFile(file);
  }

  Future<PickedLetter?> pickImage() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2400,
    );
    return _fromXFile(file);
  }

  Future<PickedLetter?> pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ["pdf"],
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return _validate(bytes, "application/pdf", "pdf");
  }

  Future<LetterExplanation> explain(PickedLetter letter) async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) {
      throw const LetterScanFailure("unauthorized");
    }
    if (letter.bytes.length > maxBytes) {
      throw const LetterScanFailure("file_too_large");
    }

    final path = "$userId/${_newId()}.${letter.extension}";
    await client.storage
        .from(bucket)
        .uploadBinary(
          path,
          letter.bytes,
          fileOptions: FileOptions(contentType: letter.mimeType, upsert: false),
        );
    try {
      await client.from("letter_scans").insert({
        "user_id": userId,
        "storage_path": path,
        "mime_type": letter.mimeType,
      });
    } catch (_) {
      // The storage trigger may already have recorded this path.
    }

    try {
      final response = await client.functions.invoke(
        "explain-letter",
        body: {"path": path},
      );
      final data = _asMap(response.data);
      final error = data["error"] as String?;
      if (error != null) throw LetterScanFailure(error);
      final explanationJson = data["explanation"];
      if (explanationJson is! Map) {
        throw const LetterScanFailure("letter_failed");
      }
      final explanation = LetterExplanation.fromJson(
        Map<String, dynamic>.from(explanationJson),
      );
      if (explanation.whatItIs.isEmpty) {
        throw const LetterScanFailure("letter_failed");
      }
      return explanation;
    } on LetterScanFailure {
      rethrow;
    } on FunctionException catch (error) {
      throw LetterScanFailure(
        _codeFromDetails(error.details) ?? "letter_failed",
      );
    } on StorageException {
      throw const LetterScanFailure("upload_failed");
    } catch (_) {
      throw const LetterScanFailure("letter_failed");
    }
  }

  Future<PickedLetter?> _fromXFile(XFile? file) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final mime = _mimeFromName(file.name, file.mimeType);
    final extension = mime == "image/png"
        ? "png"
        : mime == "image/webp"
        ? "webp"
        : "jpg";
    return _validate(
      bytes,
      mime == "image/png" || mime == "image/webp" ? mime : "image/jpeg",
      extension,
    );
  }

  PickedLetter _validate(Uint8List bytes, String mimeType, String extension) {
    if (bytes.isEmpty) throw const LetterScanFailure("empty_file");
    if (bytes.length > maxBytes) {
      throw const LetterScanFailure("file_too_large");
    }
    return PickedLetter(bytes: bytes, mimeType: mimeType, extension: extension);
  }

  String _mimeFromName(String name, String? mimeType) {
    final lower = (mimeType ?? name).toLowerCase();
    if (lower.contains("png")) return "image/png";
    if (lower.contains("webp")) return "image/webp";
    if (lower.contains("pdf")) return "application/pdf";
    return "image/jpeg";
  }

  String _newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int value) => value.toRadixString(16).padLeft(2, "0");
    final joined = bytes.map(hex).join();
    return "${joined.substring(0, 8)}-${joined.substring(8, 12)}-${joined.substring(12, 16)}-${joined.substring(16, 20)}-${joined.substring(20)}";
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.isNotEmpty) {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }

  String? _codeFromDetails(Object? details) {
    if (details is Map && details["error"] is String) {
      return details["error"] as String;
    }
    if (details is String && details.isNotEmpty) {
      try {
        final decoded = jsonDecode(details);
        if (decoded is Map && decoded["error"] is String) {
          return decoded["error"] as String;
        }
      } catch (_) {}
    }
    return null;
  }
}
