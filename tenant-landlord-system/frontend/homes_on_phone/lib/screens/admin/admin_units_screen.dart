import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/building_admin_service.dart';
import '../../models/building_model.dart';
import '../../models/building_unit_model.dart';
import 'building_unit_detail_screen.dart';

class AdminUnitsScreen extends StatefulWidget {
  const AdminUnitsScreen({super.key});

  @override
  State<AdminUnitsScreen> createState() => _AdminUnitsScreenState();
}

class _AdminUnitsScreenState extends State<AdminUnitsScreen> {
  final BuildingAdminService _service = BuildingAdminService();
  final _formKey = GlobalKey<FormState>();
  final _unitNumberController = TextEditingController();
  final _priceController = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;
  List<BuildingModel> _buildings = [];
  List<BuildingUnitModel> _units = [];
  String? _selectedBuildingId;

  @override
  void initState() {
    super.initState();
    _loadBuildings();
  }

  Future<void> _loadBuildings() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.token == null) return;

    setState(() => _isLoading = true);
    try {
      final buildings = await _service.getBuildings(authProvider.token!);
      if (!mounted) return;
      setState(() {
        _buildings = buildings;
        if (_buildings.isNotEmpty && _selectedBuildingId == null) {
          _selectedBuildingId = _buildings.first.id;
        }
      });
      await _loadUnits();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load buildings: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadUnits() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.token == null || _selectedBuildingId == null) return;

    try {
      final units = await _service.getUnits(
        authProvider.token!,
        _selectedBuildingId!,
      );
      if (!mounted) return;
      setState(() => _units = units);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load units: $e')),
      );
    }
  }

  Future<void> _addUnit() async {
    if (!_formKey.currentState!.validate()) return;
    final authProvider = context.read<AuthProvider>();
    if (authProvider.token == null || _selectedBuildingId == null) return;

    setState(() => _isSubmitting = true);
    try {
      final price = double.parse(_priceController.text.trim());
      final unit = await _service.createUnit(
        authProvider.token!,
        _selectedBuildingId!,
        _unitNumberController.text.trim(),
        price,
      );
      if (!mounted) return;
      setState(() {
        _units.add(unit);
        _unitNumberController.clear();
        _priceController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unit added')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add unit: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _unitNumberController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    return status == 'VACANT' ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Units'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBuildings,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedBuildingId,
                    items: _buildings
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text('${b.name} • ${b.location}'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) async {
                      setState(() => _selectedBuildingId = value);
                      await _loadUnits();
                    },
                    decoration: const InputDecoration(
                      labelText: 'Select Building',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Unit',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _unitNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Unit Number',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                      ? 'Required'
                                      : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _priceController,
                              decoration: const InputDecoration(
                                labelText: 'Price',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                final parsed = double.tryParse(value.trim());
                                if (parsed == null) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSubmitting ? null : _addUnit,
                                child: _isSubmitting
                                    ? const SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Text('Add Unit'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_units.isEmpty)
                    const Center(child: Text('No units for this building'))
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: _units.length,
                      itemBuilder: (context, index) {
                        final unit = _units[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BuildingUnitDetailScreen(unit: unit),
                              ),
                            );
                          },
                          child: Card(
                            color: _statusColor(unit.status).withValues(alpha: 0.1),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    unit.unitNumber,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text('Ksh ${unit.price.toStringAsFixed(0)}'),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _statusColor(unit.status),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      unit.status,
                                      style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}
