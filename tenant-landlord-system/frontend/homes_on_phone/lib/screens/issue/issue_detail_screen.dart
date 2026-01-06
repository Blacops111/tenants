import 'package:flutter/material.dart';
import '../../models/issue_model.dart';

class IssueDetailScreen extends StatelessWidget {
  final IssueModel issue;

  const IssueDetailScreen({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(issue.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Description: ${issue.description}'),
            const SizedBox(height: 8),
            Text('Status: ${issue.status}'),
            const SizedBox(height: 8),
            Text('Priority: ${issue.priority}'),
            const SizedBox(height: 8),
            Text('Created: ${issue.createdAt.toString()}'),
            const SizedBox(height: 16),
            if (issue.images.isNotEmpty) ...[
              const Text('Images:'),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: issue.images.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Image.network(
                        issue.images[index],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
