import 'dart:typed_data';
import 'dart:ui' as ui;

Future<Uint8List> encodeResultPng(
  Uint8List bytes, {
  required bool isFree,
}) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  ui.Image? image;
  try {
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final largest =
        descriptor.width > descriptor.height
            ? descriptor.width
            : descriptor.height;
    final scale = isFree && largest > 512 ? 512 / largest : 1.0;
    codec = await descriptor.instantiateCodec(
      targetWidth: (descriptor.width * scale).round().clamp(
        1,
        descriptor.width,
      ),
      targetHeight: (descriptor.height * scale).round().clamp(
        1,
        descriptor.height,
      ),
    );
    image = (await codec.getNextFrame()).image;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) throw StateError('Could not encode image');
    return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
  } finally {
    image?.dispose();
    codec?.dispose();
    descriptor?.dispose();
    buffer.dispose();
  }
}
