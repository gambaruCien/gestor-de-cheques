import 'package:flutter_test/flutter_test.dart';
import 'package:retrograde_cosmic/models.dart';

void main() {
  group('Payee Model Test', () {
    test('Payee properties are correctly assigned', () {
      final payee = Payee(id: 1, name: 'Proveedor Test');
      expect(payee.id, 1);
      expect(payee.name, 'Proveedor Test');
    });

    test('Payee toMap returns correct map', () {
      final payee = Payee(id: 1, name: 'Proveedor Test');
      final map = payee.toMap();
      expect(map['id'], 1);
      expect(map['name'], 'Proveedor Test');
    });

    test('Payee fromMap returns correct object', () {
      final map = {'id': 1, 'name': 'Proveedor Test'};
      final payee = Payee.fromMap(map);
      expect(payee.id, 1);
      expect(payee.name, 'Proveedor Test');
    });
  });
}
