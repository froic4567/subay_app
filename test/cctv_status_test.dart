import 'package:flutter_test/flutter_test.dart';
import 'package:subay/services/cctv_service.dart';

Map<String, dynamic> _doc({double? waterLevel, String? status}) => {
      if (waterLevel != null) 'water_level': waterLevel,
      if (status != null) 'status': status,
      'location': {
        'type': 'Point',
        'coordinates': [124.65, 8.48],
      },
    };

void main() {
  group('CctvService.resolveStatus', () {
    test('normal band is 0.00 through 0.30 m', () {
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.0)), 'NORMAL');
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.14)), 'NORMAL');
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.30)), 'NORMAL');
    });

    test('alert band is above 0.30 through below 0.50 m', () {
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.31)), 'ALERT');
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.35)), 'ALERT');
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.499)), 'ALERT');
    });

    test('danger band starts at 0.50 m', () {
      expect(CctvService.resolveStatus(_doc(waterLevel: 0.50)), 'DANGER');
      expect(CctvService.resolveStatus(_doc(waterLevel: 1.20)), 'DANGER');
    });

    test('stale database status cannot override a normal reading', () {
      expect(
        CctvService.resolveStatus(_doc(waterLevel: 0.14, status: 'danger')),
        'NORMAL',
      );
      expect(
        CctvService.resolveStatus(_doc(waterLevel: 0.35, status: 'DANGER')),
        'ALERT',
      );
    });

    test('falls back to stored status when water level is missing', () {
      expect(CctvService.resolveStatus(_doc(status: 'alert')), 'ALERT');
      expect(CctvService.resolveStatus(_doc(status: 'danger')), 'DANGER');
      expect(CctvService.resolveStatus(_doc(status: 'normal')), 'NORMAL');
    });
  });
}
