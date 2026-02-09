import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${authProvider.user?.displayName ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Email: ${authProvider.user?.email ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Role: ${authProvider.role ?? 'N/A'}'),
          ],
        ),
      ),
    );
  }
}
