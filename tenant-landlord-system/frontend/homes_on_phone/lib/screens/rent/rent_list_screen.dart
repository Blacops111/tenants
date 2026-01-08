import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/rent_service.dart';
import '../../models/rent_payment_model.dart';
import 'rent_payment_screen.dart';

class RentListScreen extends StatefulWidget {
  final String tenancyId;

  const RentListScreen({super.key, required this.tenancyId});

  @override
  State<RentListScreen> createState() => _RentListScreenState();
}

class _RentListScreenState extends State<RentListScreen> {
  final RentService _rentService = RentService();
  List<RentPaymentModel> _rentPayments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRentPayments();
  }

  Future<void> _loadRentPayments() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      final rentPayments = await _rentService.getRentPayments(authProvider.token!, widget.tenancyId);
      if (mounted) {
        setState(() {
          _rentPayments = rentPayments;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading rent payments: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rent Payments'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rentPayments.isEmpty
              ? const Center(child: Text('No rent payments found'))
              : ListView.builder(
                  itemCount: _rentPayments.length,
                  itemBuilder: (context, index) {
                    final payment = _rentPayments[index];
                    return ListTile(
                      title: Text('Due: ${payment.dueDate.toString()}'),
                      subtitle: Text('Status: ${payment.status}'),
                      trailing: Text('\$${payment.amount}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RentPaymentScreen(payment: payment),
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
