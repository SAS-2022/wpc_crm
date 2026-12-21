import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/whatsapp/wa_media_viewer.dart';

void main() {
  test('zoom keeps the point under the pointer and the photo in view', () {
    final z = WaZoomController()..viewport = const Size(800, 600);
    z.zoomAt(const Offset(200, 150), 2);
    expect(z.scale, closeTo(2, 1e-9));
    // The point under the pointer stays: (200,150) * 2 + offset = (200,150).
    expect(z.value.storage[12], closeTo(-200, 1e-9));
    expect(z.value.storage[13], closeTo(-150, 1e-9));
    z.panBy(const Offset(500, 500)); // can't drag past the edge
    expect(z.value.storage[12], 0);
    expect(z.value.storage[13], 0);
    z.panBy(const Offset(-5000, -5000));
    expect(z.value.storage[12], closeTo(-800, 1e-9));
    expect(z.value.storage[13], closeTo(-600, 1e-9));
    z.step(100);
    expect(z.scale, WaZoomController.maxScale);
    z.step(0.001);
    expect(z.scale, 1);
    expect(z.value, Matrix4.identity());
  });
}
