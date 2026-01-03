import 'package:flutter_test/flutter_test.dart';
import 'package:retrograde_cosmic/models.dart';

void main() {
  group('Check Model Test', () {
    test('Check properties are correctly assigned', () {
      final now = DateTime.now();
      final check = Check(
        id: 1,
        issuanceDate: now,
        dueDate: now.add(const Duration(days: 30)),
        bank: 'Banco A',
        amount: 1000.0,
        payeeId: 1,
        status: CheckStatus.pending,
      );

      expect(check.id, 1);
      expect(check.bank, 'Banco A');
      expect(check.amount, 1000.0);
      expect(check.status, CheckStatus.pending);
    });

    test('Check toMap converts enums and dates to supported types', () {
      final now = DateTime.now();
      final check = Check(
        id: 1,
        issuanceDate: now,
        dueDate: now.add(const Duration(days: 30)),
        bank: 'Banco A',
        amount: 1000.0,
        payeeId: 1,
        status: CheckStatus.pending,
      );

      final map = check.toMap();
      expect(map['status'], 'Pendiente'); // Enum to String
      expect(map['issuanceDate'], isA<int>()); // DateTime to millis
      expect(map['dueDate'], isA<int>());
    });

     test('Check fromMap converts supported types back to objects', () {
      final now = DateTime.now(); // Note: precision might be lost if using millis, usually strict equality checks need to account for that. 
      // We will use millisecondsSinceEpoch for simplicity in storage.
      
      final map = {
        'id': 1,
        'issuanceDate': now.millisecondsSinceEpoch,
        'dueDate': now.add(const Duration(days: 30)).millisecondsSinceEpoch,
        'bank': 'Banco A',
        'amount': 1000.0,
        'payeeId': 1,
        'status': 'Pendiente',
      };

      final check = Check.fromMap(map);
      expect(check.status, CheckStatus.pending);
      expect(check.amount, 1000.0);
      // Allow for minimal difference if any, but millis should be exact
      expect(check.issuanceDate.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    });
  });
}
