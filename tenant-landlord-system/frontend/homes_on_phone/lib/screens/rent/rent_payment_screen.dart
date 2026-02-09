import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/rent_payment_model.dart';
import '../../providers/rent_provider.dart';
import '../../providers/auth_provider.dart';

class RentPaymentScreen extends StatelessWidget {
  final RentPaymentModel payment;

  const RentPaymentScreen({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rent Payment Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: \$${payment.amount}'),
            const SizedBox(height: 8),
            Text('Due Date: ${payment.dueDate.toLocal().toString().split(' ').first}'),
            const SizedBox(height: 8),
            Text('Status: ${payment.status}'),
            const SizedBox(height: 8),
            Text(
              'Payment Date: ${payment.paidDate != null ? payment.paidDate!.toLocal().toString().split(' ').first : 'Not paid'}',
            ),
            const SizedBox(height: 8),
            Text('Created: ${payment.createdAt.toLocal().toString().split(' ').first}'),
            const SizedBox(height: 16),
            if (payment.status.toLowerCase() == 'pending') ...[
              ElevatedButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirm Payment'),
                      content: Text('Pay \$${payment.amount} now?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Pay'),
                        ),
                      ],
                    ),
                  );

                  if (confirm != true) return;

                  if (!context.mounted) return;

                  try {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Processing payment...')),
                    );

                    final authProvider =
                        Provider.of<AuthProvider>(context, listen: false);
                    final rentProvider =
                        Provider.of<RentProvider>(context, listen: false);

                    await rentProvider.updateRentPayment(
                      authProvider.token!,
                      payment.tenancyId,
                      payment.id,
                      payment.amount,
                      payment.dueDate,
                      DateTime.now(),
                      'paid',
                      'In-App',
                      'TXN-${DateTime.now().millisecondsSinceEpoch}',
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Payment successful')),
                      );
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Payment failed: $e')),
                      );
                    }
                  }
                },
                child: const Text('Pay Now'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
