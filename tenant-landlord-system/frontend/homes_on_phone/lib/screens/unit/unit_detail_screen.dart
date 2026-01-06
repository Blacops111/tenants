import 'package:flutter/material.dart';
import '../../models/unit_model.dart';

class UnitDetailScreen extends StatelessWidget {
  final UnitModel unit;

  const UnitDetailScreen({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Unit ${unit.unitNumber}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Unit Number: ${unit.unitNumber}'),
            const SizedBox(height: 8),
            Text('Status: ${unit.status}'),
            const SizedBox(height: 8),
            Text('Created: ${unit.createdAt.toString()}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                
              },
              child: const Text('View Tenancy'),
            ),
          ],
        ),
      ),
    );
  }
}
