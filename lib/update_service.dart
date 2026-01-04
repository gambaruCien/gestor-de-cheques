import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateService {
  // TODO: Replace with your actual version file URL (e.g., GitHub raw content)
  static const String _versionUrl = 'https://raw.githubusercontent.com/gambaruCien/gestor-de-cheques/main/version.json';

  Future<void> checkForUpdates(BuildContext context, {bool silent = false}) async {
    try {
      // 1. Get Local Version
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version;
      // Remove build number for comparison if semver is strict, but usually version is 1.0.0
      
      // 2. Get Remote Version
      // Note: This will fail until the URL is valid. Handling that gracefully.
      // For testing, update _versionUrl or mock response.
      final response = await http.get(Uri.parse(_versionUrl));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String remoteVersion = data['version'];
        String downloadUrl = data['url'];
        
        if (_isUpdateAvailable(currentVersion, remoteVersion)) {
          if (context.mounted) {
            _showUpdateDialog(context, remoteVersion, downloadUrl);
          }
        } else {
          if (!silent && context.mounted) {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ya tienes la última versión.')),
            );
          }
        }
      } else {
         if (!silent) debugPrint('Error fetching updates: ${response.statusCode}');
      }
    } catch (e) {
      if (!silent) debugPrint('Error checking updates: $e');
      if (!silent && context.mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al buscar actualizaciones: $e')),
         );
      }
    }
  }

  bool _isUpdateAvailable(String current, String remote) {
    // Simple comparison logic (split by dot)
    List<int> cParts = current.split('.').map(int.parse).toList();
    List<int> rParts = remote.split('.').map(int.parse).toList();
    
    for (int i = 0; i < rParts.length; i++) {
      int r = rParts[i];
      int c = i < cParts.length ? cParts[i] : 0;
      
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  void _showUpdateDialog(BuildContext context, String version, String url) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('¡Nueva Actualización!'),
        content: Text('La versión $version está disponible. Es importante actualizar para tener las últimas mejoras.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Más tarde'),
          ),
          ElevatedButton(
            onPressed: () async {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            child: const Text('Descargar'),
          ),
        ],
      ),
    );
  }
}
