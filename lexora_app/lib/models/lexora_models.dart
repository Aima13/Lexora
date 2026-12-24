class LexoraUser {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String language;
  final String phone;
  final String city;
  final String accountType;
  final bool notificationsEnabled;
  final String plan;
  final int extraDocumentCredits;
  final bool isSandbox;

  LexoraUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.language,
    required this.phone,
    required this.city,
    required this.accountType,
    required this.notificationsEnabled,
    required this.plan,
    required this.extraDocumentCredits,
    required this.isSandbox,
  });

  factory LexoraUser.fromJson(Map<String, dynamic> j) {
    final sub = (j['subscription'] as Map?)?.cast<String, dynamic>() ?? {};
    return LexoraUser(
      id: (j['userId'] ?? j['id'] ?? j['_id'] ?? '').toString(),
      fullName: (j['fullName'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      role: (j['role'] ?? 'user').toString(),
      language: (j['language'] ?? 'English').toString(),
      phone: (j['phone'] ?? '').toString(),
      city: (j['city'] ?? '').toString(),
      accountType: (j['accountType'] ?? 'individual').toString(),
      notificationsEnabled: j['notificationsEnabled'] != false,
      plan: (sub['plan'] ?? 'free').toString(),
      extraDocumentCredits: (sub['extraDocumentCredits'] as num?)?.toInt() ?? 0,
      isSandbox: sub['isSandbox'] != false,
    );
  }

  bool get isUrdu => language.toLowerCase() == 'urdu';

  String get languageDisplay => isUrdu ? 'اردو (Urdu)' : 'English';

  String get firstName {
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'there';
  }

  String get planDisplay {
    switch (plan) {
      case 'premium':
        return 'Premium plan${isSandbox ? " (sandbox)" : ""}';
      case 'lawyer':
        return 'Lawyer plan';
      default:
        return isUrdu ? 'مفت پلان (10 دن کے لیے)' : 'Free plan for 10 days';
    }
  }
}

class MissingQuestion {
  final String id;
  final String question;
  final String type; // document | question
  final String reason;
  final String status; // pending | answered | unavailable | skipped
  final String answer;

  MissingQuestion({
    required this.id,
    required this.question,
    required this.type,
    required this.reason,
    required this.status,
    required this.answer,
  });

  factory MissingQuestion.fromJson(Map<String, dynamic> j) {
    return MissingQuestion(
      id: (j['id'] ?? '').toString(),
      question: (j['question'] ?? '').toString(),
      type: (j['type'] ?? 'question').toString(),
      reason: (j['reason'] ?? '').toString(),
      status: (j['status'] ?? 'pending').toString(),
      answer: (j['answer'] ?? '').toString(),
    );
  }
}

class IntakeMessage {
  final String role;
  final String content;
  final DateTime? timestamp;

  IntakeMessage({required this.role, required this.content, this.timestamp});

  factory IntakeMessage.fromJson(Map<String, dynamic> j) => IntakeMessage(
        role: (j['role'] ?? 'assistant').toString(),
        content: (j['content'] ?? '').toString(),
        timestamp: DateTime.tryParse((j['timestamp'] ?? '').toString()),
      );
}

class LexoraCase {
  final String id;
  final String title;
  final String category;
  final String description;
  final String claimSummary;
  final List<Map<String, dynamic>> parties;
  final double disputeAmount;
  final String currency;
  final String timePeriod;
  final String desiredOutcome;
  final String status;
  final int completedSteps;
  final int totalSteps;
  final int progressPercent;
  final String nextActionTitle;
  final String nextActionDescription;
  final String nextActionRoute;
  final int documentCount;
  final List<IntakeMessage> intakeMessages;
  final bool intakeCompleted;
  final int intakeStep;
  final List<MissingQuestion> missingQuestions;
  final Map<String, dynamic> analysis;
  final String workflowStatus;
  final DateTime? updatedAt;

  LexoraCase({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.claimSummary,
    required this.parties,
    required this.disputeAmount,
    required this.currency,
    required this.timePeriod,
    required this.desiredOutcome,
    required this.status,
    required this.completedSteps,
    required this.totalSteps,
    required this.progressPercent,
    required this.nextActionTitle,
    required this.nextActionDescription,
    required this.nextActionRoute,
    required this.documentCount,
    required this.intakeMessages,
    required this.intakeCompleted,
    required this.intakeStep,
    required this.missingQuestions,
    required this.analysis,
    required this.workflowStatus,
    this.updatedAt,
  });

  factory LexoraCase.fromJson(Map<String, dynamic> j) {
    final prog = (j['progress'] as Map?)?.cast<String, dynamic>() ?? {};
    final wf = (j['workflowState'] as Map?)?.cast<String, dynamic>() ?? {};
    return LexoraCase(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      category: (j['category'] ?? 'other').toString(),
      description: (j['description'] ?? '').toString(),
      claimSummary: (j['claimSummary'] ?? '').toString(),
      parties: ((j['parties'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      disputeAmount: (j['disputeAmount'] as num?)?.toDouble() ?? 0,
      currency: (j['currency'] ?? 'PKR').toString(),
      timePeriod: (j['timePeriod'] ?? '').toString(),
      desiredOutcome: (j['desiredOutcome'] ?? '').toString(),
      status: (j['status'] ?? 'gathering_evidence').toString(),
      completedSteps: (prog['completedSteps'] as num?)?.toInt() ?? 1,
      totalSteps: (prog['totalSteps'] as num?)?.toInt() ?? 5,
      progressPercent: (prog['percent'] as num?)?.toInt() ?? 20,
      nextActionTitle: (prog['nextActionTitle'] ?? 'Continue case preparation').toString(),
      nextActionDescription: (prog['nextActionDescription'] ?? '').toString(),
      nextActionRoute: (prog['nextActionRoute'] ?? 'intake').toString(),
      documentCount: (j['documentCount'] as num?)?.toInt() ?? 0,
      intakeMessages: ((j['intakeMessages'] as List?) ?? [])
          .map((e) => IntakeMessage.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      intakeCompleted: j['intakeCompleted'] == true,
      intakeStep: (j['intakeStep'] as num?)?.toInt() ?? 1,
      missingQuestions: ((j['missingQuestions'] as List?) ?? [])
          .map((e) => MissingQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      analysis: (j['analysis'] as Map?)?.cast<String, dynamic>() ?? {},
      workflowStatus: (wf['status'] ?? 'idle').toString(),
      updatedAt: DateTime.tryParse((j['updatedAt'] ?? '').toString()),
    );
  }

  String get categoryLabel {
    switch (category) {
      case 'rental':
        return 'Rental dispute';
      case 'payment':
        return 'Payment dispute';
      case 'employment':
        return 'Employment dispute';
      case 'contract':
        return 'Contract dispute';
      default:
        return 'Other dispute';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'draft':
        return 'Draft';
      case 'intake_in_progress':
        return 'Intake in progress';
      case 'gathering_evidence':
        return 'Gathering evidence';
      case 'analyzing':
        return 'Analyzing';
      case 'needs_information':
        return 'Needs information';
      case 'ready_for_report':
        return 'Ready for report';
      case 'report_generated':
        return 'Report ready';
      case 'under_review':
        return 'Review requested';
      default:
        return status.replaceAll('_', ' ');
    }
  }

  int get pendingMissingCount =>
      missingQuestions.where((q) => q.status == 'pending').length;
}

class LexoraDocument {
  final String id;
  final String caseId;
  final String? caseTitle;
  final String originalFileName;
  final String fileUrl;
  final String fileType;
  final String documentCategory;
  final String extractedText;
  final Map<String, dynamic> extractedFacts;
  final String processingStatus;
  final String processingError;
  final String ocrMethod;
  final String aiMode;
  final bool userConfirmed;
  final DateTime? createdAt;

  LexoraDocument({
    required this.id,
    required this.caseId,
    this.caseTitle,
    required this.originalFileName,
    required this.fileUrl,
    required this.fileType,
    required this.documentCategory,
    required this.extractedText,
    required this.extractedFacts,
    required this.processingStatus,
    required this.processingError,
    required this.ocrMethod,
    required this.aiMode,
    required this.userConfirmed,
    this.createdAt,
  });

  factory LexoraDocument.fromJson(Map<String, dynamic> j) {
    final caseField = j['caseId'];
    String cid = '';
    String? ctitle;
    if (caseField is Map) {
      cid = (caseField['_id'] ?? '').toString();
      ctitle = caseField['title']?.toString();
    } else {
      cid = (caseField ?? '').toString();
    }
    return LexoraDocument(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      caseId: cid,
      caseTitle: ctitle,
      originalFileName: (j['originalFileName'] ?? 'Document').toString(),
      fileUrl: (j['fileUrl'] ?? '').toString(),
      fileType: (j['fileType'] ?? 'other').toString(),
      documentCategory: (j['documentCategory'] ?? 'unclassified').toString(),
      extractedText: (j['extractedText'] ?? '').toString(),
      extractedFacts: (j['extractedFacts'] as Map?)?.cast<String, dynamic>() ?? {},
      processingStatus: (j['processingStatus'] ?? 'uploaded').toString(),
      processingError: (j['processingError'] ?? '').toString(),
      ocrMethod: (j['ocrMethod'] ?? 'none').toString(),
      aiMode: (j['aiMode'] ?? 'none').toString(),
      userConfirmed: j['userConfirmed'] == true,
      createdAt: DateTime.tryParse((j['createdAt'] ?? '').toString()),
    );
  }

  String get categoryLabel =>
      documentCategory.replaceAll('_', ' ').replaceFirstMapped(
            RegExp(r'^[a-z]'),
            (m) => m.group(0)!.toUpperCase(),
          );

  String get statusLabel {
    switch (processingStatus) {
      case 'uploaded':
        return 'Uploaded';
      case 'processing':
        return 'Processing';
      case 'analysis_complete':
        return 'Analysis complete';
      case 'needs_review':
        return 'Needs review';
      case 'failed':
        return 'Failed';
      default:
        return processingStatus;
    }
  }
}

class LexoraTimelineEvent {
  final String id;
  final String eventDate;
  final String title;
  final String description;
  final List<String> sourceReferences;
  final String sourceType;
  final String verificationStatus;

  LexoraTimelineEvent({
    required this.id,
    required this.eventDate,
    required this.title,
    required this.description,
    required this.sourceReferences,
    required this.sourceType,
    required this.verificationStatus,
  });

  factory LexoraTimelineEvent.fromJson(Map<String, dynamic> j) =>
      LexoraTimelineEvent(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        eventDate: (j['eventDate'] ?? 'Date to confirm').toString(),
        title: (j['title'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        sourceReferences: ((j['sourceReferences'] as List?) ?? [])
            .map((e) => e.toString())
            .toList(),
        sourceType: (j['sourceType'] ?? 'user_statement').toString(),
        verificationStatus: (j['verificationStatus'] ?? 'needs_verification').toString(),
      );
}

class LexoraEvidence {
  final String id;
  final String documentLabel;
  final String claimText;
  final String description;
  final String sourceReference;
  final String relevance;
  final String verificationStatus;

  LexoraEvidence({
    required this.id,
    required this.documentLabel,
    required this.claimText,
    required this.description,
    required this.sourceReference,
    required this.relevance,
    required this.verificationStatus,
  });

  factory LexoraEvidence.fromJson(Map<String, dynamic> j) => LexoraEvidence(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        documentLabel: (j['documentLabel'] ?? '').toString(),
        claimText: (j['claimText'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        sourceReference: (j['sourceReference'] ?? '').toString(),
        relevance: (j['relevance'] ?? 'supporting').toString(),
        verificationStatus: (j['verificationStatus'] ?? 'needs_verification').toString(),
      );
}

class LexoraReport {
  final String id;
  final String caseId;
  final String title;
  final String reportUrl;
  final Map<String, dynamic> content;
  final String validationStatus;
  final List<String> validationNotes;
  final DateTime? generatedAt;

  LexoraReport({
    required this.id,
    required this.caseId,
    required this.title,
    required this.reportUrl,
    required this.content,
    required this.validationStatus,
    required this.validationNotes,
    this.generatedAt,
  });

  factory LexoraReport.fromJson(Map<String, dynamic> j) => LexoraReport(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        caseId: (j['caseId'] ?? '').toString(),
        title: (j['title'] ?? 'Case preparation report').toString(),
        reportUrl: (j['reportUrl'] ?? '').toString(),
        content: (j['content'] as Map?)?.cast<String, dynamic>() ?? {},
        validationStatus: (j['validationStatus'] ?? 'needs_review').toString(),
        validationNotes: ((j['validationNotes'] as List?) ?? [])
            .map((e) => e.toString())
            .toList(),
        generatedAt: DateTime.tryParse((j['generatedAt'] ?? '').toString()),
      );
}

class LexoraNotification {
  final String id;
  final String? caseId;
  final String title;
  final String body;
  final String category;
  final bool read;
  final DateTime? createdAt;

  LexoraNotification({
    required this.id,
    this.caseId,
    required this.title,
    required this.body,
    required this.category,
    required this.read,
    this.createdAt,
  });

  factory LexoraNotification.fromJson(Map<String, dynamic> j) =>
      LexoraNotification(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        caseId: j['caseId']?.toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        category: (j['category'] ?? 'case').toString(),
        read: j['read'] == true,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '').toString()),
      );
}
