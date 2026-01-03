import 'package:flutter/foundation.dart';
import 'dart:collection';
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

  Map<String, dynamic> get summary => calculateSummary(_checks);
  Map<String, double> get monthlySummary => calculateMonthlySummary(_checks);

  Future<void> loadData() async {
    _payees = await _dbHelper.getPayees();
    _banks = await _dbHelper.getBanks();
    _checks = await _dbHelper.getChecks();
    notifyListeners();
  }

  Future<void> addPayee(String name) async {
    final payee = Payee(name: name);
    final id = await _dbHelper.insertPayee(payee);
    await loadData();
  }

  Future<void> addBank(String name) async {
    final bank = Bank(name: name);
    await _dbHelper.insertBank(bank);
    await loadData();
  }

  Future<void> addCheck(Check check) async {
    await _dbHelper.insertCheck(check);
    await loadData();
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
  
  Map<String, double> calculateSummary(List<Check> checks) {
    double today = 0;
    double week = 0;
    double month = 0;
    double year = 0;
    
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    // Start of next day for comparison might be easier, or just strip time.
    
    for (var check in checks) {
      if (check.status != CheckStatus.pending) continue;
      
      // Strip time from check due date for comparison?
      // Usually due date is Date only, but we stored as millis.
      // Let's strip time from check.dueDate
      final due = DateTime(check.dueDate.year, check.dueDate.month, check.dueDate.day);
      
      final diff = due.difference(todayDate).inDays;
      
      if (diff == 0) {
        today += check.amount;
      }
      
      // Week: 0 to 6 days? Or "This Week" (Sunday-Saturday)?
      // Spec: "Vencen esta Semana". Usually means "Last 7 days" or "Current Calendar Week".
      // Let's interpret as "Next 7 days" including today.
      if (diff >= 0 && diff < 7) {
        week += check.amount;
      }
      
      // Month: "This Month" usually means "Current Month" (e.g. Jan 1 to Jan 31).
      if (due.month == todayDate.month && due.year == todayDate.year) {
        month += check.amount;
      }
      
      // Year: "This Year"
      if (due.year == todayDate.year) {
         year += check.amount;
      }
    }
    
    return {
      'today': today,
      'week': week,
      'month': month,
      'year': year,
    };
  }

  Map<String, double> calculateMonthlySummary(List<Check> checks) {
    // Map of "Month Year" -> Amount
    // Use SplayTreeMap to ensure keys (yyyy-MM) are sorted chronologically
    final monthly = SplayTreeMap<String, double>();
    
    final now = DateTime.now();
    // Start looking from NEXT month? Or current month forward?
    // User said "meses futuros", replacing "Este Año".
    // "Future months in which there are checks". 
    // Usually means excluding current month if "Este Mes" card exists.
    // Or just all future months including current if relevant?
    // Since "Este Mes" exists separately, let's show months strictly AFTER this month.
    
    final nextMonthStart = DateTime(now.year, now.month + 1, 1);

    for (var check in checks) {
       if (check.status != CheckStatus.pending) continue;
       
       final due = DateTime(check.dueDate.year, check.dueDate.month, check.dueDate.day);
       
       if (due.isBefore(nextMonthStart)) continue;

       // Key format: "MM/yyyy" or readable "Month Year"
       // Use a sortable key or just handle sorting in UI?
       // Let's use "yyyy-MM" for sorting simplicity in keys, UI can format.
       final key = "${due.year}-${due.month.toString().padLeft(2, '0')}";
       
       monthly[key] = (monthly[key] ?? 0) + check.amount;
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
