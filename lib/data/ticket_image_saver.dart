import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../core/result.dart';

/// Captures a [RepaintBoundary] ticket widget at high DPR and saves it locally
/// to Android MediaStore (`Pictures/StageSeat`) or the app documents folder.
final class TicketImageSaver {
  const TicketImageSaver();

  static const _channel = MethodChannel('stageseat/ticket_media');

  Future<Result<String>> saveBoundaryAsPng(
    GlobalKey boundaryKey, {
    required String bookingCode,
  }) async {
    try {
      final obj = boundaryKey.currentContext?.findRenderObject();
      if (obj is! RenderRepaintBoundary) {
        return const Err(Failure.imageSaveFailed);
      }
      final ui.Image image = await obj.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return const Err(Failure.imageSaveFailed);

      final bytes = byteData.buffer.asUint8List();
      final safeCode = bookingCode.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      final fileName = 'StageSeat-$safeCode.png';

      if (defaultTargetPlatform == TargetPlatform.android) {
        final savedPath = await _channel.invokeMethod<String>(
          'saveTicketPng',
          {'bytes': bytes, 'fileName': fileName},
        );
        if (savedPath != null && savedPath.isNotEmpty) {
          return Ok(savedPath);
        }
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      await file.writeAsBytes(bytes, flush: true);
      return Ok(file.path);
    } on Object {
      return const Err(Failure.imageSaveFailed);
    }
  }
}
