import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/landlord_dashboard.dart';
import 'screens/dashboard/tenant_dashboard.dart';
import 'screens/dashboard/caretaker_dashboard.dart';

class HomesOnPhoneApp extends StatelessWidget {
  const HomesOnPhoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homes On Phone',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/landlord-dashboard': (context) => const LandlordDashboard(),
        '/tenant-dashboard': (context) => const TenantDashboard(),
        '/caretaker-dashboard': (context) => const CaretakerDashboard(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authProvider.user != null) {
          // TODO: Determine user role and navigate to appropriate dashboard
          return const LandlordDashboard(); // Default for now
        }

        return const LoginScreen();
      },
    );
  }
}
