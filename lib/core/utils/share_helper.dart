import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static Future<void> shareRepaintBoundary({
    required GlobalKey boundaryKey,
    required String fallbackText,
  }) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        // Fallback to text
        await SharePlus.instance.share(ShareParams(text: fallbackText));
        return;
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData?.buffer.asUint8List();

      if (pngBytes == null) {
        await SharePlus.instance.share(ShareParams(text: fallbackText));
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/share_news_${DateTime.now().millisecondsSinceEpoch}.png').create();
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: fallbackText,
        ),
      );
    } catch (e) {
      debugPrint('Share image generation failed: $e');
      await SharePlus.instance.share(ShareParams(text: fallbackText));
    }
  }
}
