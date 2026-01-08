import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/tenancy_service.dart';
import '../../models/tenancy_model.dart';
import 'tenancy_detail_screen.dart';

class TenancyListScreen extends StatefulWidget {
  const TenancyListScreen({super.key});

  @override
  State<TenancyListScreen> createState() => _TenancyListScreenState();
}

class _TenancyListScreenState extends State<TenancyListScreen> {
  final TenancyService _tenancyService = TenancyService();
  List<TenancyModel> _tenancies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTenancies();
  }

  Future<void> _loadTenancies() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      final tenancies = await _tenancyService.getTenancies(authProvider.token!);
      setState(() {
        _tenancies = tenancies;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tenancies: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenancies'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tenancies.isEmpty
              ? const Center(child: Text('No tenancies found'))
              : ListView.builder(
                  itemCount: _tenancies.length,
                  itemBuilder: (context, index) {
                    final tenancy = _tenancies[index];
                    return ListTile(
                      title: Text('Unit ${tenancy.unitId}'),
                      subtitle: Text('Tenant: ${tenancy.tenantId} | Status: ${tenancy.status}'),
                      trailing: Text('\$${tenancy.rentAmount}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TenancyDetailScreen(tenancy: tenancy),
                          ),
                        );
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
