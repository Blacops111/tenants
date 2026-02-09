import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/property_service.dart';
import '../../services/tenancy_service.dart';
import '../../services/rent_service.dart';
import '../../models/rent_payment_model.dart';

class SystemReportsScreen extends StatefulWidget {
  const SystemReportsScreen({super.key});

  @override
  State<SystemReportsScreen> createState() => _SystemReportsScreenState();
}

class _SystemReportsScreenState extends State<SystemReportsScreen> {
  final PropertyService _propertyService = PropertyService();
  final TenancyService _tenancyService = TenancyService();
  final RentService _rentService = RentService();

  bool _isLoading = true;
  String? _error;
  int _propertyCount = 0;
  int _tenancyCount = 0;
  int _rentCount = 0;
  double _paidTotal = 0;
  double _pendingTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final properties = await _propertyService.getProperties(authProvider.token!);
      final tenancies = await _tenancyService.getTenancies(authProvider.token!);
      final rentPayments = await _rentService.getRentPayments(authProvider.token!, '');

      final totals = _computeTotals(rentPayments);

      if (!mounted) return;
      setState(() {
        _propertyCount = properties.length;
        _tenancyCount = tenancies.length;
        _rentCount = rentPayments.length;
        _paidTotal = totals.paidTotal;
        _pendingTotal = totals.pendingTotal;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  _RentTotals _computeTotals(List<RentPaymentModel> payments) {
    double paid = 0;
    double pending = 0;
    for (final payment in payments) {
      final status = payment.status.toLowerCase();
      if (status == 'paid') {
        paid += payment.amount;
      } else {
        pending += payment.amount;
      }
    }
    return _RentTotals(paidTotal: paid, pendingTotal: pending);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Reports'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : RefreshIndicator(
                  onRefresh: _loadReports,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildStatCard('Total Properties', _propertyCount.toString(), Icons.business, Colors.blue),
                      _buildStatCard('Active Tenancies', _tenancyCount.toString(), Icons.assignment, Colors.green),
                      _buildStatCard('Rent Payments', _rentCount.toString(), Icons.payment, Colors.orange),
                      _buildStatCard('Paid Total', '\$${_paidTotal.toStringAsFixed(2)}', Icons.check_circle, Colors.teal),
                      _buildStatCard('Pending Total', '\$${_pendingTotal.toStringAsFixed(2)}', Icons.schedule, Colors.redAccent),
                      const SizedBox(height: 12),
                      const Text(
                        'Pull to refresh for the latest numbers.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? 'Unknown error',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadReports,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _RentTotals {
  final double paidTotal;
  final double pendingTotal;

  const _RentTotals({
    required this.paidTotal,
    required this.pendingTotal,
  });
}
