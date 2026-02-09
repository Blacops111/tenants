import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';

class AdminUserRolesScreen extends StatefulWidget {
  const AdminUserRolesScreen({super.key});

  @override
  State<AdminUserRolesScreen> createState() => _AdminUserRolesScreenState();
}

class _AdminUserRolesScreenState extends State<AdminUserRolesScreen> {
  final List<String> _roles = const ['Admin', 'Landlord', 'Caretaker', 'Tenant'];
  final Map<String, String> _selectedRoles = {};
  final Set<String> _updatingUserIds = {};
  final TextEditingController _searchController = TextEditingController();
  final int _pageSize = 20;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();
      final userProvider = context.read<UserProvider>();
      if (authProvider.token != null) {
        await userProvider.fetchUsers(authProvider.token!);
      }
    });
  }

  Future<void> _refresh() async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    if (authProvider.token != null) {
      await userProvider.fetchUsers(authProvider.token!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final query = _searchController.text.trim().toLowerCase();
    final allUsers = userProvider.users;
    final filteredUsers = query.isEmpty
        ? allUsers
        : allUsers.where((u) {
            final name = (u.name ?? '').toLowerCase();
            final email = u.email.toLowerCase();
            final role = u.role.toLowerCase();
            return name.contains(query) ||
                email.contains(query) ||
                role.contains(query);
          }).toList();

    final totalPages = (filteredUsers.length / _pageSize).ceil();
    final safeTotalPages = totalPages == 0 ? 1 : totalPages;
    final page = _currentPage.clamp(0, safeTotalPages - 1);
    final startIndex = page * _pageSize;
    final endIndex = (startIndex + _pageSize).clamp(0, filteredUsers.length);
    final pageUsers = filteredUsers.sublist(
      startIndex,
      endIndex,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Roles'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: userProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search by name, email, or role',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (_) {
                        setState(() {
                          _currentPage = 0;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        Text(
                          '${filteredUsers.length} users',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: page > 0
                              ? () => setState(() => _currentPage = page - 1)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(
                          'Page ${page + 1} of $safeTotalPages',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        IconButton(
                          onPressed: page < safeTotalPages - 1
                              ? () => setState(() => _currentPage = page + 1)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: pageUsers.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 48),
                              Center(child: Text('No users found')),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: pageUsers.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final user = pageUsers[index];
                              final role = _roles.contains(user.role)
                                  ? user.role
                                  : 'Tenant';
                              final selectedRole = _selectedRoles[user.id] ?? role;
                              final isUpdating = _updatingUserIds.contains(user.id);
                              final canSave = selectedRole != role && !isUpdating;

                              return _buildUserCard(
                                context,
                                user,
                                selectedRole,
                                canSave,
                                isUpdating,
                                authProvider.token,
                                userProvider,
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUserCard(
    BuildContext context,
    UserModel user,
    String selectedRole,
    bool canSave,
    bool isUpdating,
    String? token,
    UserProvider userProvider,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.name?.isNotEmpty == true ? user.name! : user.email,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _roles
                        .map(
                          (role) => DropdownMenuItem(
                            value: role,
                            child: Text(role),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedRoles[user.id] = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: canSave && token != null
                        ? () async {
                            setState(() {
                              _updatingUserIds.add(user.id);
                            });
                            try {
                              await userProvider.updateUserRole(
                                token,
                                user.id,
                                selectedRole,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Role updated')),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed: $e')),
                              );
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _updatingUserIds.remove(user.id);
                                });
                              }
                            }
                          }
                        : null,
                    child: isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
