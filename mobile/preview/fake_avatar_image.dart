// Ảnh đại diện giả: tự vẽ, không tải và không nhúng file ảnh nào.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

const _side = 96.0;

class FakeAvatarImage extends ImageProvider<FakeAvatarImage> {
  /// Vẽ một hình người đơn giản.
  const FakeAvatarImage() : fails = false;

  /// Giả ảnh không tải được (mất mạng, đường dẫn chết).
  const FakeAvatarImage.broken() : fails = true;

  final bool fails;

  @override
  Future<FakeAvatarImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    FakeAvatarImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_load());

  Future<ImageInfo> _load() async {
    if (fails) throw StateError('bản giả không có ảnh');
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = const Color(0xFF7C9A6D);
    canvas.drawRect(const Rect.fromLTWH(0, 0, _side, _side), paint);
    paint.color = const Color(0xFFF1E3C8);
    canvas
      ..drawCircle(const Offset(_side / 2, _side * 0.4), _side * 0.18, paint)
      ..drawCircle(const Offset(_side / 2, _side), _side * 0.34, paint);
    final image = await recorder.endRecording().toImage(
      _side.toInt(),
      _side.toInt(),
    );
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) =>
      other is FakeAvatarImage && other.fails == fails;

  @override
  int get hashCode => fails.hashCode;
}
