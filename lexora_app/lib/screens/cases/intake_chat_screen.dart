import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../models/lexora_models.dart';
import '../../widgets/lexora_components.dart';
import 'case_workspace_screen.dart';

/// AI-assisted conversational intake matching `03_Intake.html`.
class IntakeChatScreen extends StatefulWidget {
  final String caseId;
  final String caseTitle;

  const IntakeChatScreen({
    super.key,
    required this.caseId,
    required this.caseTitle,
  });

  @override
  State<IntakeChatScreen> createState() => _IntakeChatScreenState();
}

class _IntakeChatScreenState extends State<IntakeChatScreen> {
  final ApiClient _api = ApiClient.instance;
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<IntakeMessage> _messages = [];
  int _step = 1;
  bool _loading = true;
  bool _sending = false;
  bool _completed = false;
  String? _aiWarning;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final data = await _api.getJson('/cases/${widget.caseId}/intake');
      _messages = ((data['messages'] as List?) ?? [])
          .map((e) => IntakeMessage.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _step = (data['intakeStep'] as num?)?.toInt() ?? 1;
      _completed = data['intakeCompleted'] == true;
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _sending = true;
      _error = null;
      _messages.add(IntakeMessage(role: 'user', content: text));
      _msgCtrl.clear();
    });
    _scrollToBottom();

    try {
      final data = await _api.postJson(
        '/cases/${widget.caseId}/intake/message',
        {'message': text},
      );
      final reply = (data['reply'] ?? '').toString();
      _messages.add(IntakeMessage(role: 'assistant', content: reply));
      _aiWarning = data['aiWarning']?.toString();
      _completed = data['intakeComplete'] == true;
      final caseObj = data['caseData'] as Map?;
      if (caseObj != null) {
        _step = (caseObj['intakeStep'] as num?)?.toInt() ?? _step;
      }
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _sending = false);
    _scrollToBottom();
  }

  void _openWorkspace() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CaseWorkspaceScreen(caseId: widget.caseId, initialTab: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.caseTitle,
              style: GoogleFonts.manrope(fontSize: 15.5, fontWeight: FontWeight.w800, color: LexoraColors.navy),
            ),
            Text(
              'Question $_step of 8',
              style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _openWorkspace,
            child: const Text('Continue later'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_aiWarning != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: LexoraFeedbackBanner.warning(_aiWarning!),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: LexoraFeedbackBanner.error(_error!),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: LexoraColors.navy))
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_sending ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _messages.length) {
                        return const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('Lexora is reviewing your answer...'),
                          ),
                        );
                      }
                      final m = _messages[i];
                      final isUser = m.role == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.82,
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isUser ? LexoraColors.navy : LexoraColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: isUser ? null : Border.all(color: LexoraColors.border),
                          ),
                          child: Text(
                            m.content,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: isUser ? LexoraColors.onGold : LexoraColors.textPrimary,
                              height: 1.45,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_completed)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: ElevatedButton(
                onPressed: _openWorkspace,
                child: const Text('Upload supporting documents'),
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: const BoxDecoration(
                color: LexoraColors.surface,
                border: Border(top: BorderSide(color: LexoraColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Write your answer...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: LexoraColors.gold),
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send, color: LexoraColors.onGold, size: 19),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
