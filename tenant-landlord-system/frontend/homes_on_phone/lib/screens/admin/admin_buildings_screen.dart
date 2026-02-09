import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/building_admin_service.dart';
import '../../models/building_model.dart';

class AdminBuildingsScreen extends StatefulWidget {
  const AdminBuildingsScreen({super.key});

  @override
  State<AdminBuildingsScreen> createState() => _AdminBuildingsScreenState();
}

class _AdminBuildingsScreenState extends State<AdminBuildingsScreen> {
  final BuildingAdminService _service = BuildingAdminService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _caretakerPhoneController = TextEditingController();
  String _type = 'RENTAL';
  bool _isLoading = false;
  bool _isSubmitting = false;
  List<BuildingModel> _buildings = [];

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
      setState(() => _buildings = buildings);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load buildings: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final authProvider = context.read<AuthProvider>();
    if (authProvider.token == null) return;

    setState(() => _isSubmitting = true);
    try {
      final building = await _service.createBuilding(
        authProvider.token!,
        _nameController.text.trim(),
        _locationController.text.trim(),
        _type,
        _caretakerPhoneController.text.trim().isEmpty
            ? null
            : _caretakerPhoneController.text.trim(),
      );

      if (!mounted) return;
      setState(() {
        _buildings.insert(0, building);
        _nameController.clear();
        _locationController.clear();
        _caretakerPhoneController.clear();
        _type = 'RENTAL';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Building added')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add building: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _caretakerPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Buildings'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadBuildings,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                        'Add Building',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Building Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Required'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Required'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _type,
                        items: const [
                          DropdownMenuItem(value: 'RENTAL', child: Text('RENTAL')),
                          DropdownMenuItem(value: 'BNB', child: Text('BNB')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _type = value);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Type',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _caretakerPhoneController,
                        decoration: const InputDecoration(
                          labelText: 'Caretaker Phone (optional)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Add Building'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_buildings.isEmpty)
              const Center(child: Text('No buildings yet'))
            else
              ..._buildings.map(
                (building) => Card(
                  child: ListTile(
                    title: Text(building.name),
                    subtitle: Text('${building.location} • ${building.type}'),
                    trailing: building.caretakerPhone?.isNotEmpty == true
                        ? Text(building.caretakerPhone!)
                        : const Text('No caretaker'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
