import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';

void main() {
  group('decodePolyline', () {
    test('decodes the canonical Google example to the known points', () {
      // The reference string from Google's encoded-polyline spec.
      final points = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
      expect(points.length, 3);
      expect(points[0].latitude, closeTo(38.5, 1e-5));
      expect(points[0].longitude, closeTo(-120.2, 1e-5));
      expect(points[1].latitude, closeTo(40.7, 1e-5));
      expect(points[1].longitude, closeTo(-120.95, 1e-5));
      expect(points[2].latitude, closeTo(43.252, 1e-5));
      expect(points[2].longitude, closeTo(-126.453, 1e-5));
    });

    test('empty input yields no points (live map falls back to a line)', () {
      expect(decodePolyline(''), isEmpty);
    });
  });
}
