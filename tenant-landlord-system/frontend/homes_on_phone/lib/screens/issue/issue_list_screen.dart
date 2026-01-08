import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/issue_service.dart';
import '../../models/issue_model.dart';
import 'issue_detail_screen.dart';
import 'add_issue_screen.dart';

class IssueListScreen extends StatefulWidget {
  final String propertyId;

  const IssueListScreen({super.key, required this.propertyId});

  @override
  State<IssueListScreen> createState() => _IssueListScreenState();
}

class _IssueListScreenState extends State<IssueListScreen> {
  final IssueService _issueService = IssueService();
  List<IssueModel> _issues = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIssues();
  }

  Future<void> _loadIssues() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      final issues = await _issueService.getIssues(authProvider.token!, widget.propertyId);
      if (mounted) {
        setState(() {
          _issues = issues;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading issues: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issues'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _issues.isEmpty
              ? const Center(child: Text('No issues found'))
              : ListView.builder(
                  itemCount: _issues.length,
                  itemBuilder: (context, index) {
                    final issue = _issues[index];
                    return ListTile(
                      title: Text(issue.title),
                      subtitle: Text('Status: ${issue.status} | Priority: ${issue.priority}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IssueDetailScreen(issue: issue),
                          ),
                        );
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddIssueScreen(propertyId: widget.propertyId),
            ),
          );
          // Refresh the list after returning from add issue screen
          _loadIssues();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
