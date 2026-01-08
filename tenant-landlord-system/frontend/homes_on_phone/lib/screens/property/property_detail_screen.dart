import 'package:flutter/material.dart';
import '../../models/property_model.dart';
import '../unit/unit_list_screen.dart';

class PropertyDetailScreen extends StatelessWidget {
  final PropertyModel property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(property.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Address: ${property.address}'),
            const SizedBox(height: 8),
            Text('Total Units: ${property.totalUnits}'),
            const SizedBox(height: 8),
            Text('Created: ${property.createdAt.toString()}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UnitListScreen(propertyId: property.id),
                  ),
                );
              },
              child: const Text('View Units'),
            ),
          ],
        ),
      ),
    );
  }
}
