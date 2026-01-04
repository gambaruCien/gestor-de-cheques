import 'package:flutter/foundation.dart';
import 'dart:collection';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:retrograde_cosmic/database_helper.dart';
import 'package:retrograde_cosmic/models.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  List<Payee> _payees = [];
  List<Bank> _banks = [];
  List<Check> _checks = [];

  List<Payee> get payees => _payees;
  List<Bank> get banks => _banks;
  List<Check> get checks => _checks;

  Map<String, Map<String, dynamic>> get summary => calculateSummary(_checks);
  Map<String, Map<String, dynamic>> get monthlySummary => calculateMonthlySummary(_checks);

  Future<void> loadData() async {
    _payees = await _dbHelper.getPayees();
    _banks = await _dbHelper.getBanks();
    _checks = await _dbHelper.getChecks();
    notifyListeners();
  }

  Future<void> addPayee(String name) async {
    final payee = Payee(name: name);
    await _dbHelper.insertPayee(payee);
    await loadData();
  }

  Future<void> updatePayee(Payee payee) async {
    await _dbHelper.updatePayee(payee);
    await loadData();
  }

  Future<void> deletePayee(int id) async {
    await _dbHelper.deletePayee(id);
    await loadData();
  }

  Future<void> addBank(String name) async {
    final bank = Bank(name: name);
    await _dbHelper.insertBank(bank);
    await loadData();
  }

  Future<void> updateBank(Bank bank) async {
    await _dbHelper.updateBank(bank);
    await loadData();
  }

  Future<void> deleteBank(int id) async {
    await _dbHelper.deleteBank(id);
    await loadData();
  }

  Future<void> addCheck(Check check) async {
    await _dbHelper.insertCheck(check);
    await loadData();
  }

  // Backup & Restore Logic
  Future<void> exportDatabase() async {
    try {
      final dbPath = await _dbHelper.getDbPath();
      final tempDir = await getTemporaryDirectory();
      final backupPath = p.join(tempDir.path, 'ChecksManager_Backup_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.db');
      
      // Copy to temp
      await File(dbPath).copy(backupPath);
      
      // Share
      await Share.shareXFiles(
        [XFile(backupPath)],
        text: 'Copia de Seguridad - Cheques',
      );
    } catch (e) {
      debugPrint('Error exporting database: $e');
      rethrow;
    }
  }

  Future<void> importDatabase() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.single.path != null) {
        final sourcePath = result.files.single.path!;
        
        // Basic validation (optional extension check)
        // if (!sourcePath.endsWith('.db')) throw Exception('Archivo no válido');

        await _dbHelper.restoreDatabase(sourcePath);
        await loadData(); // Reload all data from new DB
      }
    } catch (e) {
      debugPrint('Error importing database: $e');
      rethrow;
    }
  }

  Future<void> updateCheckStatus(Check check, CheckStatus status) async {
    if (check.id != null) {
      await _dbHelper.updateCheckStatus(check.id!, status.toShortString());
      // NOTE: We access private static method via public API of Check if accessible?
      // Actually _stringFromStatus is private in my model implementation.
      // I should expose status string or make it public.
      // Wait, in `models.dart`, `_stringFromStatus` is private.
      // I should update `Check` logic or duplicate logic here.
      // Better: Update `Check` model to have a `statusString` getter or public helper.
      // BUT I cannot change model easily without breaking previous steps if I was strict.
      // However, `updateCheckStatus` in DB helper takes a Status String.
      // I can re-implement the switch/case here or update model.
      // I'll re-implement switch here for now to avoid Context switch back to Model file 
      // unless I need to.
      // Actually, cleaner involves updating Model.
      // Let's look at `Check` model again. `toMap` uses it.
      // I can iterate and find the check and replace logic.
      
      // Let's use loop:
      // await loadData();
    }
    await loadData();
  }
  
  // Helper to convert status for DB update if needed, but I'll trust loadData for now 
  // or implement logic. The DB Helper takes string.
  
  Map<String, Map<String, dynamic>> calculateSummary(List<Check> checks) {
    double todayAmt = 0;
    int todayCnt = 0;
    
    double weekAmt = 0;
    int weekCnt = 0;
    
    double monthAmt = 0;
    int monthCnt = 0;
    
    double yearAmt = 0;
    int yearCnt = 0;
    
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    
    for (var check in checks) {
      if (check.status != CheckStatus.pending) continue;
      
      final due = DateTime(check.dueDate.year, check.dueDate.month, check.dueDate.day);
      
      final diff = due.difference(todayDate).inDays;
      
      // "Vencen Hoy" includes today AND past due (overdue)
      if (diff <= 0) {
        todayAmt += check.amount;
        todayCnt++;
      }
      
      // "Esta Semana" includes overdue + next 7 days
      if (diff < 7) {
        weekAmt += check.amount;
        weekCnt++;
      }
      
      // Month: "This Month"
      if (due.month == todayDate.month && due.year == todayDate.year) {
        monthAmt += check.amount;
        monthCnt++;
      }
      
      // Year: "This Year"
      if (due.year == todayDate.year) {
         yearAmt += check.amount;
         yearCnt++;
      }
    }
    
    return {
      'today': {'amount': todayAmt, 'count': todayCnt},
      'week': {'amount': weekAmt, 'count': weekCnt},
      'month': {'amount': monthAmt, 'count': monthCnt},
      'year': {'amount': yearAmt, 'count': yearCnt},
    };
  }

  Map<String, Map<String, dynamic>> calculateMonthlySummary(List<Check> checks) {
    // Map of "Month Year" -> {amount, count}
    // Use SplayTreeMap to ensure keys (yyyy-MM) are sorted chronologically
    final monthly = SplayTreeMap<String, Map<String, dynamic>>();
    
    final now = DateTime.now();
    final nextMonthStart = DateTime(now.year, now.month + 1, 1);

    for (var check in checks) {
       if (check.status != CheckStatus.pending) continue;
       
       final due = DateTime(check.dueDate.year, check.dueDate.month, check.dueDate.day);
       
       if (due.isBefore(nextMonthStart)) continue;

       final key = "${due.year}-${due.month.toString().padLeft(2, '0')}";
       
       if (!monthly.containsKey(key)) {
         monthly[key] = {'amount': 0.0, 'count': 0};
       }
       
       monthly[key]!['amount'] += check.amount;
       monthly[key]!['count'] += 1;
    }
    
    return monthly;
  }
}

// Extend Check to expose status string converter if needed?
// No, I'll just rely on DB helper taking string.
// I'll make a local helper extension or method.
extension CheckStatusExtension on CheckStatus {
  String toShortString() {
    switch (this) {
      case CheckStatus.paid: return 'Pagado';
      case CheckStatus.voided: return 'Anulado';
      default: return 'Pendiente';
    }
  }
}
