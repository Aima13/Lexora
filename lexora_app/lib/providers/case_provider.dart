import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/lexora_models.dart';

class CaseProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  List<LexoraCase> _cases = [];
  List<LexoraDocument> _allDocuments = [];
  List<LexoraNotification> _notifications = [];

  // Active case detail workspace
  LexoraCase? _activeCase;
  List<LexoraDocument> _activeDocuments = [];
  List<LexoraTimelineEvent> _activeTimeline = [];
  List<LexoraEvidence> _activeEvidence = [];
  List<LexoraReport> _activeReports = [];
  List<Map<String, dynamic>> _activeAgentTasks = [];

  bool _loading = false;
  bool _analyzing = false;
  String? _error;
  String? _aiNotice;

  List<LexoraCase> get cases => _cases;
  List<LexoraDocument> get allDocuments => _allDocuments;
  List<LexoraNotification> get notifications => _notifications;
  int get unreadNotificationCount => _notifications.where((n) => !n.read).length;

  LexoraCase? get activeCase => _activeCase;
  List<LexoraDocument> get activeDocuments => _activeDocuments;
  List<LexoraTimelineEvent> get activeTimeline => _activeTimeline;
  List<LexoraEvidence> get activeEvidence => _activeEvidence;
  List<LexoraReport> get activeReports => _activeReports;
  List<Map<String, dynamic>> get activeAgentTasks => _activeAgentTasks;

  bool get loading => _loading;
  bool get analyzing => _analyzing;
  String? get error => _error;
  String? get aiNotice => _aiNotice;

  void clear() {
    _cases = [];
    _allDocuments = [];
    _notifications = [];
    _activeCase = null;
    _activeDocuments = [];
    _activeTimeline = [];
    _activeEvidence = [];
    _activeReports = [];
    _activeAgentTasks = [];
    _error = null;
    _aiNotice = null;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await Future.wait([
        _api.getJson('/cases'),
        _api.getJson('/notifications'),
      ]);
      _cases = ((res[0]['cases'] as List?) ?? [])
          .map((e) => LexoraCase.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _notifications = ((res[1]['notifications'] as List?) ?? [])
          .map((e) => LexoraNotification.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadAllDocuments() async {
    try {
      final data = await _api.getJson('/documents');
      _allDocuments = ((data['documents'] as List?) ?? [])
          .map((e) => LexoraDocument.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    try {
      await _api.postJson('/notifications/read-all');
      _notifications = _notifications
          .map((n) => LexoraNotification(
                id: n.id,
                caseId: n.caseId,
                title: n.title,
                body: n.body,
                category: n.category,
                read: true,
                createdAt: n.createdAt,
              ))
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<LexoraCase> createCase({
    required String title,
    required String category,
    required String description,
    String? otherPartyName,
    double? disputeAmount,
    String? timePeriod,
    String? desiredOutcome,
    bool isDraft = false,
  }) async {
    final data = await _api.postJson('/cases', {
      'title': title,
      'category': category,
      'description': description,
      if (otherPartyName != null && otherPartyName.isNotEmpty)
        'otherPartyName': otherPartyName,
      if (disputeAmount != null) 'disputeAmount': disputeAmount,
      if (timePeriod != null && timePeriod.isNotEmpty) 'timePeriod': timePeriod,
      if (desiredOutcome != null && desiredOutcome.isNotEmpty)
        'desiredOutcome': desiredOutcome,
      'isDraft': isDraft,
    });
    final created = LexoraCase.fromJson(Map<String, dynamic>.from(data['case'] as Map));
    _cases.insert(0, created);
    _activeCase = created;
    notifyListeners();
    return created;
  }

  Future<void> loadCaseDetail(String caseId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.getJson('/cases/$caseId');
      _activeCase = LexoraCase.fromJson(Map<String, dynamic>.from(data['case'] as Map));
      _activeDocuments = ((data['documents'] as List?) ?? [])
          .map((e) => LexoraDocument.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _activeTimeline = ((data['timeline'] as List?) ?? [])
          .map((e) => LexoraTimelineEvent.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _activeEvidence = ((data['evidence'] as List?) ?? [])
          .map((e) => LexoraEvidence.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _activeReports = ((data['reports'] as List?) ?? [])
          .map((e) => LexoraReport.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _activeAgentTasks = ((data['agentTasks'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> deleteCase(String caseId) async {
    try {
      await _api.deleteJson('/cases/$caseId');
      _cases.removeWhere((c) => c.id == caseId);
      if (_activeCase?.id == caseId) _activeCase = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>> uploadDocument({
    required String caseId,
    required String filePath,
    required String fileName,
    bool autoAnalyze = true,
  }) async {
    final data = await _api.uploadFile(
      path: '/cases/$caseId/documents',
      filePath: filePath,
      fileName: fileName,
      fields: {'autoAnalyze': autoAnalyze.toString()},
    );
    await loadCaseDetail(caseId);
    return data;
  }

  Future<LexoraDocument> reanalyzeDocument(String docId, String caseId) async {
    final data = await _api.postJson('/documents/$docId/analyze');
    final doc = LexoraDocument.fromJson(Map<String, dynamic>.from(data['document'] as Map));
    await loadCaseDetail(caseId);
    return doc;
  }

  Future<void> confirmDocument(String docId, String caseId) async {
    await _api.postJson('/documents/$docId/confirm');
    await loadCaseDetail(caseId);
  }

  Future<void> deleteDocument(String docId, String caseId) async {
    await _api.deleteJson('/documents/$docId');
    await loadCaseDetail(caseId);
  }

  Future<void> runAnalysisPipeline(String caseId) async {
    _analyzing = true;
    _aiNotice = null;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.postJson('/cases/$caseId/analyze');
      _aiNotice = data['aiWarning']?.toString();
      await loadCaseDetail(caseId);
    } catch (e) {
      _error = e.toString();
    }
    _analyzing = false;
    notifyListeners();
  }

  Future<void> answerMissingQuestion({
    required String caseId,
    required String questionId,
    required String status,
    String answer = '',
  }) async {
    await _api.postJson('/cases/$caseId/missing/$questionId', {
      'status': status,
      'answer': answer,
    });
    await loadCaseDetail(caseId);
  }

  Future<void> updateTimelineEvent({
    required String caseId,
    required String eventId,
    required String eventDate,
    required String title,
    required String description,
  }) async {
    await _api.putJson('/cases/$caseId/timeline/$eventId', {
      'eventDate': eventDate,
      'title': title,
      'description': description,
      'verificationStatus': 'user_confirmed',
    });
    await loadCaseDetail(caseId);
  }

  Future<LexoraReport> generateReport(String caseId) async {
    _loading = true;
    notifyListeners();
    try {
      final data = await _api.postJson('/cases/$caseId/reports');
      final report = LexoraReport.fromJson(Map<String, dynamic>.from(data['report'] as Map));
      await loadCaseDetail(caseId);
      return report;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
