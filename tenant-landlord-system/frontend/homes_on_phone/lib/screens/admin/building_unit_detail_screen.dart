import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/building_unit_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/building_admin_service.dart';

class BuildingUnitDetailScreen extends StatefulWidget {
  final BuildingUnitModel unit;

  const BuildingUnitDetailScreen({super.key, required this.unit});

  @override
  State<BuildingUnitDetailScreen> createState() => _BuildingUnitDetailScreenState();
}

class _BuildingUnitDetailScreenState extends State<BuildingUnitDetailScreen> {
  final BuildingAdminService _service = BuildingAdminService();
  bool _isUpdating = false;
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.unit.status;
  }

  Future<void> _updateStatus() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.token == null) return;

    setState(() => _isUpdating = true);
    try {
      final updated = await _service.updateUnitStatus(
        authProvider.token!,
        widget.unit.id,
        _status,
      );
      if (!mounted) return;
      setState(() {
        _status = updated.status;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Unit ${widget.unit.unitNumber}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unit Number: ${widget.unit.unitNumber}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text('Price: Ksh ${widget.unit.price.toStringAsFixed(0)}'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'VACANT', child: Text('VACANT')),
                    DropdownMenuItem(value: 'OCCUPIED', child: Text('OCCUPIED')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _status = value);
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isUpdating ? null : _updateStatus,
                    child: _isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save Status'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
