import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tenancy_provider.dart';
import '../../models/tenancy_model.dart';
import '../unit/unit_list_screen.dart';
import '../rent/rent_list_screen.dart';
import '../issue/issue_list_screen.dart';
import '../auth/profile_screen.dart';

class TenantDashboard extends StatefulWidget {
  const TenantDashboard({super.key});

  @override
  State<TenantDashboard> createState() => _TenantDashboardState();
}

class _TenantDashboardState extends State<TenantDashboard> {
  TenancyModel? _tenancy;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTenancy();
  }

  Future<void> _loadTenancy() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tenancyProvider = Provider.of<TenancyProvider>(context, listen: false);

    try {
      await tenancyProvider.fetchTenancies(authProvider.token!);
      final tenancies = tenancyProvider.tenancies;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _tenancy = tenancies.isNotEmpty ? tenancies.first : null;
            _isLoading = false;
          });
        }
      });
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading tenancy: $e')),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                      if (_tenancy != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UnitListScreen(propertyId: _tenancy!.propertyId),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No active tenancy found. Please contact your landlord.')),
                        );
                      }
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Rent Payment',
                    Icons.payment,
                    Colors.green,
                    () {
                      if (_tenancy != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RentListScreen(tenancyId: _tenancy!.id),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No active tenancy found. Please contact your landlord.')),
                        );
                      }
                    },
                  ),
                  _buildActionCard(
                    context,
                    'Report Issue',
                    Icons.report_problem,
                    Colors.orange,
                    () {
                      if (_tenancy != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IssueListScreen(propertyId: _tenancy!.propertyId),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No active tenancy found. Please contact your landlord.')),
                        );
                      }
                    },
                  ),
                  _buildActionCard(
                    context,
                    'My Profile',
                    Icons.person,
                    Colors.purple,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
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
