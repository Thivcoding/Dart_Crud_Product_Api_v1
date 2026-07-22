import 'dart:io';
import 'dart:math';

class FileHandler {
  // =====================================================
  // UPLOAD DIRECTORY
  // =====================================================

  static const String uploadDirectory =
      'uploads/products';

  // =====================================================
  // ALLOWED IMAGE EXTENSIONS
  // =====================================================

  static const List<String> allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  // =====================================================
  // MAX FILE SIZE
  // 5 MB
  // =====================================================

  static const int maxFileSize =
      5 * 1024 * 1024;

  // =====================================================
  // CREATE UPLOAD DIRECTORY
  // =====================================================

  static Future<void> createUploadDirectory() async {
    final directory =
        Directory(uploadDirectory);

    if (!await directory.exists()) {
      await directory.create(
        recursive: true,
      );
    }
  }

  // =====================================================
  // GET FILE EXTENSION
  // =====================================================

  static String getExtension(
    String fileName,
  ) {
    return fileName
        .split('.')
        .last
        .toLowerCase();
  }

  // =====================================================
  // VALIDATE IMAGE EXTENSION
  // =====================================================

  static bool isAllowedImage(
    String fileName,
  ) {
    final extension =
        getExtension(fileName);

    return allowedExtensions
        .contains(extension);
  }

  // =====================================================
  // GENERATE UNIQUE FILE NAME
  // =====================================================

  static String generateFileName(
    String originalName,
  ) {
    final extension =
        getExtension(originalName);

    final timestamp =
        DateTime.now()
            .millisecondsSinceEpoch;

    final random =
        Random().nextInt(999999);

    return '${timestamp}_$random.$extension';
  }

  // =====================================================
  // SAVE IMAGE
  // =====================================================

  static Future<String> saveImage({
    required List<int> bytes,
    required String originalName,
  }) async {
    // Create directory
    await createUploadDirectory();

    // Validate extension
    if (!isAllowedImage(originalName)) {
      throw Exception(
        'Invalid image type. '
        'Only jpg, jpeg, png and webp are allowed.',
      );
    }

    // Validate file size
    if (bytes.length > maxFileSize) {
      throw Exception(
        'Image size cannot exceed 5MB.',
      );
    }

    // Generate unique name
    final fileName =
        generateFileName(originalName);

    // Full file path
    final filePath =
        '$uploadDirectory/$fileName';

    // Create file
    final file = File(filePath);

    // Write image bytes
    await file.writeAsBytes(bytes);

    // Return only file name
    return fileName;
  }

  // =====================================================
  // DELETE IMAGE
  // =====================================================

  static Future<void> deleteImage(
    String? fileName,
  ) async {
    if (fileName == null ||
        fileName.isEmpty) {
      return;
    }

    final file = File(
      '$uploadDirectory/$fileName',
    );

    if (await file.exists()) {
      await file.delete();
    }
  }

  // =====================================================
  // CHECK IMAGE EXISTS
  // =====================================================

  static Future<bool> imageExists(
    String? fileName,
  ) async {
    if (fileName == null ||
        fileName.isEmpty) {
      return false;
    }

    final file = File(
      '$uploadDirectory/$fileName',
    );

    return await file.exists();
  }
}