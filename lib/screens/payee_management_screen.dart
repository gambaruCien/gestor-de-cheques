import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/models.dart';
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
                leading: CircleAvatar(child: Text(payee.name.isNotEmpty ? payee.name[0] : '?')),
                title: Text(payee.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showPayeeDialog(context, payee: payee),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(context, provider, payee.id!),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPayeeDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showPayeeDialog(BuildContext context, {Payee? payee}) {
    final isEditing = payee != null;
    final controller = TextEditingController(text: isEditing ? payee.name : '');
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'Editar Proveedor' : 'Nuevo Proveedor'),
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
                final provider = Provider.of<AppProvider>(context, listen: false);
                if (isEditing) {
                   // Ensure we keep the ID and update name
                   // We need to create a new Payee object or update existing.
                   // Payee fields are final? Yes. So new object.
                   final updated = Payee(id: payee.id, name: name);
                   await provider.updatePayee(updated);
                } else {
                   await provider.addPayee(name);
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
        title: const Text('Eliminar Proveedor'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await provider.deletePayee(id);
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
