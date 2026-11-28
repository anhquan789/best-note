import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          ListTile(title: const Text('Hồ sơ'), trailing: const Icon(Icons.chevron_right), onTap: () => context.go('/settings/profile')),
          const Padding(padding: EdgeInsets.all(16), child: Text('SCR-SET-HOME — chưa triển khai')),
        ],
      ),
    );
  }
}
