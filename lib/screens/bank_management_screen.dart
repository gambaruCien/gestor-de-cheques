import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/providers.dart';

class BankManagementScreen extends StatelessWidget {
  const BankManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bancos')),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final banks = provider.banks;
          if (banks.isEmpty) {
            return const Center(child: Text('No hay bancos registrados.'));
          }
          return ListView.builder(
            itemCount: banks.length,
            itemBuilder: (context, index) {
              final bank = banks[index];
              return ListTile(
                leading: const Icon(Icons.account_balance),
                title: Text(bank.name),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBankDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddBankDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Banco'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await Provider.of<AppProvider>(context, listen: false).addBank(name);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
