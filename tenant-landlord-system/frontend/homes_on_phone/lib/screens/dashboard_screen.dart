import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final role = authProvider.role;
      if (role == 'Landlord') {
        Navigator.pushReplacementNamed(context, '/landlord-dashboard');
      } else if (role == 'Tenant') {
        Navigator.pushReplacementNamed(context, '/tenant-dashboard');
      } else if (role == 'Caretaker') {
        Navigator.pushReplacementNamed(context, '/caretaker-dashboard');
      } else if (role == 'Admin') {
        Navigator.pushReplacementNamed(context, '/landlord-dashboard');
      }
    });

    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
