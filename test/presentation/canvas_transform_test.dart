import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/presentation/seat_map/canvas_transform.dart';

void main() {
  test('toCanvas and toLogical are exact inverses within float epsilon', () {
    final t = CanvasTransform.fit(
      const Size(800, 600),
      const Rect.fromLTWH(32, 8, 1126, 744),
    );
    const probes = [
      Offset(60, 130),
      Offset(600, 55),
      Offset(1130, 724),
      Offset(520, 380),
    ];
    for (final p in probes) {
      final roundTrip = t.toLogical(t.toCanvas(p));
      expect((roundTrip.dx - p.dx).abs(), lessThan(1e-6));
      expect((roundTrip.dy - p.dy).abs(), lessThan(1e-6));
    }

    final camera = Matrix4.identity()
      ..translateByDouble(42.5, -18.25, 0, 1)
      ..scaleByDouble(2.4, 2.4, 1, 1);
    final viewportPt = MatrixUtils.transformPoint(camera, t.toCanvas(const Offset(520, 130)));
    final back = t.viewportToLogical(viewportPt, camera);
    expect((back.dx - 520).abs(), lessThan(1e-4));
    expect((back.dy - 130).abs(), lessThan(1e-4));
  });
}
