import 'dart:convert';
import 'dart:typed_data';

import 'package:shelf/shelf.dart';

class MultipartFileData {
  final String fieldName;
  final String fileName;
  final String contentType;
  final Uint8List bytes;

  MultipartFileData({
    required this.fieldName,
    required this.fileName,
    required this.contentType,
    required this.bytes,
  });
}

class MultipartData {
  final Map<String, String> fields;
  final List<MultipartFileData> files;

  MultipartData({
    required this.fields,
    required this.files,
  });
}

class MultipartHelper {
  // =====================================================
  // PARSE MULTIPART
  // =====================================================

  static Future<MultipartData> parse(
    Request request,
  ) async {
    final contentType =
        request.headers['content-type'];

    if (contentType == null ||
        !contentType
            .toLowerCase()
            .contains('multipart/form-data')) {
      throw Exception(
        'Content-Type must be multipart/form-data',
      );
    }

    // ===================================================
    // GET BOUNDARY
    // ===================================================

    final boundaryMatch = RegExp(
      r'boundary=(?:"([^"]+)"|([^;]+))',
      caseSensitive: false,
    ).firstMatch(contentType);

    if (boundaryMatch == null) {
      throw Exception(
        'Multipart boundary not found',
      );
    }

    final boundary =
        boundaryMatch.group(1) ??
        boundaryMatch.group(2)!;

    // ===================================================
    // READ REQUEST BODY
    // ===================================================

    final body =
        await request.read().fold<List<int>>(
      <int>[],
      (
        previous,
        element,
      ) {
        previous.addAll(element);
        return previous;
      },
    );

    if (body.isEmpty) {
      throw Exception(
        'Multipart request body is empty',
      );
    }

    // ===================================================
    // MULTIPART BOUNDARY
    // ===================================================

    final boundaryBytes = utf8.encode(
      '--$boundary',
    );

    final parts = _splitBytes(
      body,
      boundaryBytes,
    );

    final fields =
        <String, String>{};

    final files =
        <MultipartFileData>[];

    // ===================================================
    // PARSE EACH PART
    // ===================================================

    for (final rawPart in parts) {
      if (rawPart.isEmpty) {
        continue;
      }

      var part = rawPart;

      // Remove leading CRLF
      if (part.length >= 2 &&
          part[0] == 13 &&
          part[1] == 10) {
        part = part.sublist(2);
      }

      // Remove trailing CRLF
      if (part.length >= 2 &&
          part[part.length - 2] == 13 &&
          part[part.length - 1] == 10) {
        part = part.sublist(
          0,
          part.length - 2,
        );
      }

      // =================================================
      // FIND HEADER / BODY SEPARATOR
      // =================================================

      final separator =
          _indexOfBytes(
        part,
        utf8.encode(
          '\r\n\r\n',
        ),
      );

      if (separator == -1) {
        continue;
      }

      // =================================================
      // HEADERS
      // =================================================

      final headerBytes =
          part.sublist(
        0,
        separator,
      );

      final dataBytes =
          part.sublist(
        separator + 4,
      );

      final headers =
          utf8.decode(
        headerBytes,
        allowMalformed: true,
      );

      // =================================================
      // CONTENT-DISPOSITION
      // =================================================

      final dispositionMatch =
          RegExp(
        r'Content-Disposition:.*?name="([^"]+)"(?:.*?filename="([^"]*)")?',
        caseSensitive: false,
        dotAll: true,
      ).firstMatch(headers);

      if (dispositionMatch == null) {
        continue;
      }

      final fieldName =
          dispositionMatch.group(1)!;

      final fileName =
          dispositionMatch.group(2);

      // =================================================
      // FILE
      // =================================================

      if (fileName != null &&
          fileName.isNotEmpty) {
        final contentTypeMatch =
            RegExp(
          r'Content-Type:\s*([^\r\n]+)',
          caseSensitive: false,
        ).firstMatch(headers);

        final fileContentType =
            contentTypeMatch
                    ?.group(1)
                    ?.trim() ??
                'application/octet-stream';

        files.add(
          MultipartFileData(
            fieldName: fieldName,
            fileName: fileName,
            contentType:
                fileContentType,
            bytes:
                Uint8List.fromList(
              dataBytes,
            ),
          ),
        );

        print(
          '📁 File detected: '
          '$fieldName -> '
          '$fileName '
          '(${dataBytes.length} bytes)',
        );
      }

      // =================================================
      // TEXT FIELD
      // =================================================

      else {
        final value =
            utf8.decode(
          dataBytes,
          allowMalformed: true,
        );

        fields[fieldName] =
            value.trim();

        print(
          '📝 Field detected: '
          '$fieldName = $value',
        );
      }
    }

    print(
      '====================================',
    );

    print(
      'Multipart fields: ${fields.length}',
    );

    print(
      'Multipart files: ${files.length}',
    );

    print(
      '====================================',
    );

    return MultipartData(
      fields: fields,
      files: files,
    );
  }

  // =====================================================
  // SPLIT BYTE ARRAY
  // =====================================================

  static List<List<int>> _splitBytes(
    List<int> data,
    List<int> delimiter,
  ) {
    final result =
        <List<int>>[];

    var start = 0;

    while (true) {
      final index =
          _indexOfBytes(
        data,
        delimiter,
        start,
      );

      if (index == -1) {
        break;
      }

      if (index > start) {
        result.add(
          data.sublist(
            start,
            index,
          ),
        );
      }

      start =
          index +
          delimiter.length;
    }

    return result;
  }

  // =====================================================
  // FIND BYTE PATTERN
  // =====================================================

  static int _indexOfBytes(
    List<int> data,
    List<int> pattern, [
    int start = 0,
  ]) {
    if (pattern.isEmpty) {
      return -1;
    }

    for (
      var i = start;
      i <= data.length - pattern.length;
      i++
    ) {
      var found = true;

      for (
        var j = 0;
        j < pattern.length;
        j++
      ) {
        if (data[i + j] !=
            pattern[j]) {
          found = false;
          break;
        }
      }

      if (found) {
        return i;
      }
    }

    return -1;
  }
}