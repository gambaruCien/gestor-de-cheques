import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/models.dart';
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
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showBankDialog(context, bank: bank),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(context, provider, bank.id!),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBankDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showBankDialog(BuildContext context, {Bank? bank}) {
    final isEditing = bank != null;
    final controller = TextEditingController(text: isEditing ? bank.name : '');
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'Editar Banco' : 'Nuevo Banco'),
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
                final provider = Provider.of<AppProvider>(context, listen: false);
                if (isEditing) {
                   final updated = Bank(id: bank.id, name: name);
                   await provider.updateBank(updated);
                } else {
                   await provider.addBank(name);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppProvider provider, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Banco'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await provider.deleteBank(id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
