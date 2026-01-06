import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LandlordDashboard extends StatelessWidget {
  const LandlordDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Landlord Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${authProvider.user?.displayName ?? authProvider.user?.email ?? 'Landlord'}!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),

            // Quick Actions Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildActionCard(
                    context,
                    'Properties',
                    Icons.home,
                    Colors.blue,
                    () {
                      // Navigate to properties
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Properties feature coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Tenants',
                    Icons.people,
                    Colors.green,
                    () {
                      // Navigate to tenants
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tenants feature coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Payments',
                    Icons.payment,
                    Colors.orange,
                    () {
                      // Navigate to payments
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Payments feature coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Reports',
                    Icons.analytics,
                    Colors.purple,
                    () {
                      // Navigate to reports
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reports feature coming soon!')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
