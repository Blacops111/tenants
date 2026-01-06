import 'package:flutter/material.dart';
import '../services/issue_service.dart';
import '../models/issue_model.dart';

class IssueProvider with ChangeNotifier {
  List<IssueModel> _issues = [];
  bool _isLoading = false;

  List<IssueModel> get issues => _issues;
  bool get isLoading => _isLoading;

  final IssueService _issueService = IssueService();

  Future<void> fetchIssues(String token, String propertyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _issues = await _issueService.getIssues(token, propertyId);
    } catch (e) {
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<IssueModel> getIssue(String token, String propertyId, String issueId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final issue = await _issueService.getIssue(token, propertyId, issueId);
      return issue;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<IssueModel> createIssue(String token, String propertyId, String unitId, String tenantId, String title, String description, String status, String priority, List<String> images) async {
    _isLoading = true;
    notifyListeners();

    try {
      final issue = await _issueService.createIssue(token, propertyId, unitId, tenantId, title, description, status, priority, images);
      _issues.add(issue);
      return issue;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<IssueModel> updateIssue(String token, String propertyId, String issueId, String unitId, String tenantId, String title, String description, String status, String priority, List<String> images) async {
    _isLoading = true;
    notifyListeners();

    try {
      final issue = await _issueService.updateIssue(token, propertyId, issueId, unitId, tenantId, title, description, status, priority, images);
      final index = _issues.indexWhere((i) => i.id == issueId);
      if (index != -1) {
        _issues[index] = issue;
      }
      return issue;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteIssue(String token, String propertyId, String issueId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _issueService.deleteIssue(token, propertyId, issueId);
      _issues.removeWhere((i) => i.id == issueId);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }
}
