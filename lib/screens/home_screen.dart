import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/providers.dart';
import 'package:retrograde_cosmic/screens/add_check_screen.dart';
import 'package:retrograde_cosmic/screens/detail_screen.dart';
import 'package:retrograde_cosmic/screens/payee_management_screen.dart';
import 'package:retrograde_cosmic/screens/bank_management_screen.dart';
import 'package:retrograde_cosmic/screens/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Trigger data load on init (or use FutureBuilder, or InitState in StatefulWidget)
    // For simplicity with StatelessWidget, we can call it in build if safe, 
    // or better, call it in main or use a StatefulWidget wrapper.
    // Provider best practice: use 'listen: false' in initState.
    // We'll convert to StatefulWidget to load data once.
    
    return const _HomeScreenContent();
  }
}

class _HomeScreenContent extends StatefulWidget {
  const _HomeScreenContent();

  @override
  State<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<_HomeScreenContent> {
  @override
  void initState() {
    super.initState();
    // Defer loading to next frame or use microtask
    Future.microtask(() => 
      Provider.of<AppProvider>(context, listen: false).loadData()
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final summary = provider.summary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestor de Cheques'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            tooltip: 'Configuración',
          ),
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PayeeManagementScreen()),
              );
            },
            tooltip: 'Gestionar Proveedores',
          ),
          IconButton(
            icon: const Icon(Icons.account_balance),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BankManagementScreen()),
              );
            },
            tooltip: 'Gestionar Bancos',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryCard(
                title: 'Vencen Hoy',
                amount: summary['today']?['amount'] ?? 0,
                count: summary['today']?['count'] ?? 0,
                color: Colors.red.shade100,
                onTap: () => _navigateToDetail(context, 'today'),
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                title: 'Esta Semana',
                amount: summary['week']?['amount'] ?? 0,
                count: summary['week']?['count'] ?? 0,
                color: Colors.orange.shade100,
                onTap: () => _navigateToDetail(context, 'week'),
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                title: 'Este Mes',
                amount: summary['month']?['amount'] ?? 0,
                count: summary['month']?['count'] ?? 0,
                color: Colors.blue.shade100,
                onTap: () => _navigateToDetail(context, 'month'),
              ),
              const SizedBox(height: 10),
              // Future Months List
              ...provider.monthlySummary.entries.map((entry) {
                final key = entry.key; // "yyyy-MM"
                final value = entry.value; // Map {amount, count}
                
                final startParts = key.split('-');
                final date = DateTime(int.parse(startParts[0]), int.parse(startParts[1]));
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SummaryCard(
                    title: _formatMonthYear(date),
                    amount: value['amount'] ?? 0,
                    count: value['count'] ?? 0,
                    color: Colors.green.shade100,
                    // Navigate to specific month detail
                    onTap: () => _navigateToDetail(context, 'month_${startParts[0]}_${startParts[1]}'), 
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddCheckScreen()),
          );
        },
        child: const Icon(Icons.add),
        tooltip: 'Nuevo Cheque',
      ),
    );
  }

  void _navigateToDetail(BuildContext context, String filterType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(filterType: filterType),
      ),
    );
  }

  String _formatMonthYear(DateTime date) {
    // Simple manual mapping for Spanish months since intl might not be fully configured/init in main
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final int count; // Added count
  final Color color;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.count, // param
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    NumberFormat.currency(locale: 'es_AR', symbol: '\$', decimalDigits: 0, customPattern: '\$ #,###').format(amount),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '($count)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                         fontWeight: FontWeight.bold,
                         color: Colors.black87
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
