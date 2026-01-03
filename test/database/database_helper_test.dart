import 'package:flutter_test/flutter_test.dart';
import 'package:retrograde_cosmic/database_helper.dart';
import 'package:retrograde_cosmic/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('DatabaseHelper Integration Test', () {
    late DatabaseHelper dbHelper;

    setUpAll(() {
      // Initialize FFI
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() {
      dbHelper = DatabaseHelper();
    });

    test('Insert and Get Payee', () async {
      // Use in-memory database for testing to avoid file persistence issues across tests
      // Note: This requires DatabaseHelper to support custom DB opening or we mock the path
      // For this test, we assume standard behavior but inside TDD we expect this to fail first.
      // We will implement DatabaseHelper to support testability.
      
      // Actually, since DatabaseHelper is singleton, resetting it is hard.
      // We will perform a basic test that assumes fresh state or cleanup.
      
      await dbHelper.initDatabase(inMemory: true);

      final payee = Payee(name: 'Proveedor Test DB');
      final id = await dbHelper.insertPayee(payee);
      expect(id, isNonZero);

      final payees = await dbHelper.getPayees();
      expect(payees.isNotEmpty, true);
      expect(payees.first.name, 'Proveedor Test DB');
    });

    test('Insert and Get Check', () async {
      await dbHelper.initDatabase(inMemory: true);
      
      // Need a payee first
      final payeeId = await dbHelper.insertPayee(Payee(name: 'Payee for Check'));

      final check = Check(
        issuanceDate: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 10)),
        bank: 'Banco A',
        amount: 500.0,
        payeeId: payeeId,
        status: CheckStatus.pending
      );

      final id = await dbHelper.insertCheck(check);
      expect(id, isNonZero);

      final checks = await dbHelper.getChecks();
      expect(checks.length, 1);
      expect(checks.first.amount, 500.0);
    });

    test('Insert and Get Bank', () async {
      await dbHelper.initDatabase(inMemory: true);
      
      final bank = Bank(name: 'Banco Personalizado');
      final id = await dbHelper.insertBank(bank);
      expect(id, isNonZero);

      final banks = await dbHelper.getBanks();
      expect(banks.isNotEmpty, true);
      expect(banks.first.name, 'Banco Personalizado');
    });
  });
}
