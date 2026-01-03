import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/providers.dart';
import 'package:retrograde_cosmic/screens/add_check_screen.dart';
import 'package:retrograde_cosmic/screens/detail_screen.dart';
import 'package:retrograde_cosmic/screens/payee_management_screen.dart';
import 'package:retrograde_cosmic/screens/bank_management_screen.dart';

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
                amount: summary['today'] ?? 0,
                color: Colors.red.shade100,
                onTap: () => _navigateToDetail(context, 'today'),
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                title: 'Esta Semana',
                amount: summary['week'] ?? 0,
                color: Colors.orange.shade100,
                onTap: () => _navigateToDetail(context, 'week'),
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                title: 'Este Mes',
                amount: summary['month'] ?? 0,
                color: Colors.blue.shade100,
                onTap: () => _navigateToDetail(context, 'month'),
              ),
              const SizedBox(height: 10),
              // Future Months List
              ...provider.monthlySummary.entries.map((entry) {
                // Formatting key "yyyy-MM" to readable "Mes Año" or just "Mes" is tricky without DateFormat.
                // But we can parse it back.
                final parts = entry.key.split('-');
                final date = DateTime(int.parse(parts[0]), int.parse(parts[1]));
                // Note: To use localized names properly, we need intl initialization which we added but commented out.
                // For now, let's just use MM/yyyy or similar simple format or hardcode generic logic.
                // Assuming user speaks Spanish, let's map month number to name roughly or reuse logic?
                // Better: Use a helper to format.
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SummaryCard(
                    title: _formatMonthYear(date),
                    amount: entry.value,
                    color: Colors.green.shade100,
                    // We need to pass a specific filter to Logic? or just pass "month" and a date?
                    // DetailScreen assumes 'today', 'week', etc. 
                    // We need to upgrade DetailScreen or add a new type like 'specific_month'.
                    // For now, let's keep it simple: Just show amounts. Navigation needs Refactor if we want "Detail of Future Month".
                    // User Request: "resumen de cada mes futuro... con su correspondiente total acumulado".
                    // Didn't strictly ask for navigation to detail for these yet, but implied structure suggests it.
                    // I will add 'specific_month' logic to DetailScreen later or pass params.
                    // To avoid large refactor now, I will just show the card.
                    // If user clicks, maybe just show all pending?
                    // Let's implement NO OP onTap or a basic one.
                    onTap: () {}, 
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
  final Color color;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.title,
    required this.amount,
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
              Text(
                '\$${amount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
