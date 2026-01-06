import 'package:flutter/material.dart';
import '../../models/tenancy_model.dart';

class TenancyDetailScreen extends StatelessWidget {
  final TenancyModel tenancy;

  const TenancyDetailScreen({super.key, required this.tenancy});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenancy Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Unit ID: ${tenancy.unitId}'),
            const SizedBox(height: 8),
            Text('Tenant ID: ${tenancy.tenantId}'),
            const SizedBox(height: 8),
            Text('Start Date: ${tenancy.startDate.toString()}'),
            const SizedBox(height: 8),
            if (tenancy.endDate != null)
              Text('End Date: ${tenancy.endDate.toString()}'),
            const SizedBox(height: 8),
            Text('Rent Amount: \$${tenancy.rentAmount}'),
            const SizedBox(height: 8),
            Text('Status: ${tenancy.status}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                
              },
              child: const Text('View Rent Payments'),
            ),
          ],
        ),
      ),
    );
  }
}
