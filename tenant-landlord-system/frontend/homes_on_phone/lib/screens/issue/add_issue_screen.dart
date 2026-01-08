import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/issue_service.dart';
import '../../services/unit_service.dart';
import '../../services/tenancy_service.dart';
import '../../services/user_service.dart';
import '../../models/unit_model.dart';
import '../../models/tenancy_model.dart';

class AddIssueScreen extends StatefulWidget {
  final String propertyId;

  const AddIssueScreen({super.key, required this.propertyId});

  @override
  State<AddIssueScreen> createState() => _AddIssueScreenState();
}

class _AddIssueScreenState extends State<AddIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final IssueService _issueService = IssueService();
  final UnitService _unitService = UnitService();
  final TenancyService _tenancyService = TenancyService();
  final UserService _userService = UserService();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedUnitId;
  String? _selectedTenantId;
  String _selectedPriority = 'Medium';
  String _selectedStatus = 'Open';

  List<UnitModel> _units = [];
  List<TenancyModel> _tenancies = [];
  Map<String, String> _tenantNames = {};
  bool _isLoading = true;
  bool _isSubmitting = false;

  final List<String> _priorities = ['Low', 'Medium', 'High', 'Urgent'];
  final List<String> _statuses = ['Open', 'In Progress', 'Resolved', 'Closed'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      final units = await _unitService.getUnits(authProvider.token!, widget.propertyId);
      final tenancies = await _tenancyService.getTenancies(authProvider.token!);

      // Filter tenancies to only those with units in this property
      final propertyUnitIds = units.map((unit) => unit.id).toSet();
      final filteredTenancies = tenancies.where((tenancy) => propertyUnitIds.contains(tenancy.unitId)).toList();

      // Fetch tenant names
      final tenantNames = <String, String>{};
      for (final tenancy in filteredTenancies) {
        try {
          final userData = await _userService.getUser(authProvider.token!, tenancy.tenantId);
          tenantNames[tenancy.tenantId] = userData['name'] ?? tenancy.tenantId;
        } catch (e) {
          // If fetching name fails, use tenantId as fallback
          tenantNames[tenancy.tenantId] = tenancy.tenantId;
        }
      }

      if (!mounted) return;

      setState(() {
        _units = units;
        _tenancies = filteredTenancies;
        _tenantNames = tenantNames;
        _isLoading = false;
      });

      // Auto-select for tenants
      if (authProvider.role == 'tenant') {
        // Assuming userId is available in authProvider
        final userTenancies = _tenancies.where((t) => t.tenantId == authProvider.userId).toList();
        if (userTenancies.isNotEmpty) {
          _selectedTenantId = userTenancies.first.tenantId;
          _selectedUnitId = userTenancies.first.unitId;
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Issue'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Unit Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedUnitId,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        border: OutlineInputBorder(),
                      ),
                      items: _units.map((unit) {
                        return DropdownMenuItem(
                          value: unit.id,
                          child: Text(unit.unitNumber),
                        );
                      }).toList(),
                      onChanged: authProvider.role == 'tenant' ? null : (value) {
                        setState(() {
                          _selectedUnitId = value;
                          // Reset tenant selection when unit changes
                          _selectedTenantId = null;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a unit';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Tenant Dropdown (only for landlords)
                    if (authProvider.role == 'landlord')
                      DropdownButtonFormField<String>(
                        value: _selectedTenantId,
                        decoration: const InputDecoration(
                          labelText: 'Tenant',
                          border: OutlineInputBorder(),
                        ),
                        items: _tenancies
                            .where((tenancy) => tenancy.unitId == _selectedUnitId)
                            .map((tenancy) {
                          return DropdownMenuItem(
                            value: tenancy.tenantId,
                            child: Text(_tenantNames[tenancy.tenantId] ?? tenancy.tenantId),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedTenantId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a tenant';
                          }
                          return null;
                        },
                      ),
                    if (authProvider.role == 'landlord') const SizedBox(height: 16),

                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Priority
                    DropdownButtonFormField<String>(
                      value: _selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: _priorities.map((priority) {
                        return DropdownMenuItem(
                          value: priority,
                          child: Text(priority),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedPriority = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Status
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedStatus = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator()
                          : const Text('Add Issue'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      await _issueService.createIssue(
        authProvider.token!,
        widget.propertyId,
        _selectedUnitId!,
        _selectedTenantId ?? authProvider.userId!, // Use selected or current user
        _titleController.text.trim(),
        _descriptionController.text.trim(),
        _selectedStatus,
        _selectedPriority,
        [], // Empty images for now
      );

      if (!mounted) return;
      Navigator.of(context).pop(); // Go back to issue list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue added successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding issue: $e')),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
}
