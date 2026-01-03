import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/providers.dart';

class PayeeManagementScreen extends StatelessWidget {
  const PayeeManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proveedores')),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final payees = provider.payees;
          if (payees.isEmpty) {
            return const Center(child: Text('No hay proveedores registrados.'));
          }
          return ListView.builder(
            itemCount: payees.length,
            itemBuilder: (context, index) {
              final payee = payees[index];
              return ListTile(
                leading: CircleAvatar(child: Text(payee.name[0])),
                title: Text(payee.name),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddPayeeDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddPayeeDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Proveedor'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre'),
          textCapitalization: TextCapitalization.sentences,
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
                // Access provider from context of the dialog or parent
                // Ideally used provider.of with listen:false
                await Provider.of<AppProvider>(context, listen: false).addPayee(name);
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
