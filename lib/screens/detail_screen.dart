import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/models.dart';
import 'package:retrograde_cosmic/providers.dart';

class DetailScreen extends StatelessWidget {
  final String filterType; // 'today', 'week', 'month', 'year'

  const DetailScreen({super.key, required this.filterType});

  String get _title {
    switch (filterType) {
      case 'today': return 'Vencen Hoy';
      case 'week': return 'Esta Semana';
      case 'month': return 'Este Mes';
      case 'year': return 'Este Año';
      default: return 'Detalle';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final checks = _filterChecks(provider.checks, filterType);
          
          if (checks.isEmpty) {
            return const Center(child: Text('No hay cheques pendientes para este periodo.'));
          }

          return ListView.builder(
            itemCount: checks.length,
            itemBuilder: (context, index) {
              final check = checks[index];
              // Find payee name
              final payeeName = provider.payees
                  .firstWhere((p) => p.id == check.payeeId, orElse: () => Payee(name: 'Desconocido'))
                  .name;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('$payeeName - \$${check.amount.toStringAsFixed(2)}'),
                  subtitle: Text(
                    'Banco: ${check.bank}\nVence: ${DateFormat('dd/MM/yyyy').format(check.dueDate)}',
                  ),
                  trailing: PopupMenuButton<CheckStatus>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (CheckStatus status) {
                      provider.updateCheckStatus(check, status);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: CheckStatus.paid,
                        child: Text('Marcar PAGADO'),
                      ),
                      const PopupMenuItem(
                        value: CheckStatus.voided,
                        child: Text('ANULAR'),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<Check> _filterChecks(List<Check> allChecks, String type) {
    // Only showing PENDING checks as per dashboard logic?
    // User Requirement: "Muestra... detalles... deben poder cambiar estado"
    // Usually Detail view from dashboard card refers to the summary card content (Pending).
    // If I show all, the counts won't match.
    // So I will filter by PENDING and Date.
    
    final pending = allChecks.where((c) => c.status == CheckStatus.pending).toList();
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    
    return pending.where((check) {
       final due = DateTime(check.dueDate.year, check.dueDate.month, check.dueDate.day);
       final diff = due.difference(todayDate).inDays;

       switch (type) {
         case 'today':
           return diff == 0;
         case 'week':
           return diff >= 0 && diff < 7;
         case 'month':
           return due.month == todayDate.month && due.year == todayDate.year; // Note: This ignores year if only checking month usually? No, must trigger on same year too.
         case 'year':
           return due.year == todayDate.year;
         default:
           return false;
       }
    }).toList();
  }
}
