import 'package:flutter_test/flutter_test.dart';
import 'package:retrograde_cosmic/models.dart';

void main() {
  group('Bank Model Test', () {
    test('Bank properties are correctly assigned', () {
      final bank = Bank(id: 1, name: 'Banco Nación');
      expect(bank.id, 1);
      expect(bank.name, 'Banco Nación');
    });

    test('Bank toMap returns correct map', () {
      final bank = Bank(id: 1, name: 'Banco Nación');
      final map = bank.toMap();
      expect(map['id'], 1);
      expect(map['name'], 'Banco Nación');
    });

    test('Bank fromMap returns correct object', () {
      final map = {'id': 1, 'name': 'Banco Nación'};
      final bank = Bank.fromMap(map);
      expect(bank.id, 1);
      expect(bank.name, 'Banco Nación');
    });
  });
}
