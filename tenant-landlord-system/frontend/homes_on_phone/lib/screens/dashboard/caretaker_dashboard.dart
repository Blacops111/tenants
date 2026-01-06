import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class CaretakerDashboard extends StatelessWidget {
  const CaretakerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Caretaker Dashboard'),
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
              'Welcome, ${authProvider.user?.displayName ?? authProvider.user?.email ?? 'Caretaker'}!',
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
                    'Assigned Properties',
                    Icons.home,
                    Colors.blue,
                    () {
                      // Navigate to assigned properties
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Assigned properties coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Maintenance Issues',
                    Icons.build,
                    Colors.green,
                    () {
                      // Navigate to maintenance issues
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Maintenance issues coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Tenant Requests',
                    Icons.message,
                    Colors.orange,
                    () {
                      // Navigate to tenant requests
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tenant requests coming soon!')),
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
                        const SnackBar(content: Text('Reports coming soon!')),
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
