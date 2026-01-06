import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class TenantDashboard extends StatelessWidget {
  const TenantDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant Dashboard'),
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
              'Welcome, ${authProvider.user?.displayName ?? authProvider.user?.email ?? 'Tenant'}!',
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
                    'My Unit',
                    Icons.home,
                    Colors.blue,
                    () {
                      // Navigate to unit details
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Unit details coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Rent Payment',
                    Icons.payment,
                    Colors.green,
                    () {
                      // Navigate to rent payment
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Rent payment coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Report Issue',
                    Icons.report_problem,
                    Colors.orange,
                    () {
                      // Navigate to report issue
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Report issue coming soon!')),
                      );
                    },
                  ),
                  _buildActionCard(
                    context,
                    'My Profile',
                    Icons.person,
                    Colors.purple,
                    () {
                      // Navigate to profile
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile coming soon!')),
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
