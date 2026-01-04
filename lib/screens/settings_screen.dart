import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/providers.dart';
import 'package:retrograde_cosmic/update_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Aplicación',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.system_update, color: Colors.indigo),
                title: const Text('Buscar Actualizaciones'),
                subtitle: const Text('Verificar si hay una nueva versión disponible'),
                onTap: () {
                  UpdateService().checkForUpdates(context);
                },
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Copia de Seguridad',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.upload_file, color: Colors.blue),
                title: const Text('Exportar Base de Datos'),
                subtitle: const Text('Crear un archivo de respaldo para guardar en Drive/Mail'),
                onTap: () async {
                  try {
                    await provider.exportDatabase();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al exportar: $e')),
                      );
                    }
                  }
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.download, color: Colors.green),
                title: const Text('Restaurar Base de Datos'),
                subtitle: const Text('Recuperar datos desde un archivo de respaldo'),
                onTap: () => _confirmRestore(context, provider),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Nota: Al restaurar se reemplazarán TODOS los datos actuales por los del archivo seleccionado.',
                  style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmRestore(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Restaurar Copia?'),
        content: const Text(
            'CUIDADO: Esto borrará todos los datos actuales y los reemplazará con los de la copia de seguridad. ¿Estás seguro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              try {
                await provider.importDatabase();
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(
                     const SnackBar(content: Text('Base de datos restaurada con éxito')),
                   );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al restaurar: $e')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sí, Restaurar'),
          ),
        ],
      ),
    );
  }
}
