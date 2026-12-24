import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import '../cases/case_workspace_screen.dart';

class _AssistantMsg {
  final String role; // user | assistant
  final String content;
  final List<Map<String, dynamic>> tools;
  final String? createdCaseId;
  final String? aiMode;

  _AssistantMsg({
    required this.role,
    required this.content,
    this.tools = const [],
    this.createdCaseId,
    this.aiMode,
  });
}

/// Real Agentic AI Chatbot backed by `POST /api/assistant/chat`.
/// Displays every backend tool call executed by the agent (cases, KB, analysis, creation).
class LexoraAssistantScreen extends StatefulWidget {
  const LexoraAssistantScreen({super.key});

  @override
  State<LexoraAssistantScreen> createState() => _LexoraAssistantScreenState();
}

class _LexoraAssistantScreenState extends State<LexoraAssistantScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  final List<_AssistantMsg> _messages = [
    _AssistantMsg(
      role: 'assistant',
      content:
          'Hi! I’m your Lexora Agentic AI Assistant. I can inspect your active cases, search Pakistan legal frameworks, run your case analysis pipeline, or even create a new case draft for you.\n\nWhat would you like help with today?',
    ),
  ];

  List<String> _suggestions = [
    'What are my active cases?',
    'What does Pakistan law say about rental deposits?',
    'How do I prepare evidence for a lawyer?',
    'Create a rental deposit dispute case',
  ];

  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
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

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _msgCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    final caseProvider = context.read<CaseProvider>();
    final history = _messages
        .map((m) => {'role': m.role, 'content': m.content})
        .toList();

    setState(() {
      _sending = true;
      _error = null;
      _messages.add(_AssistantMsg(role: 'user', content: text));
      if (preset == null) _msgCtrl.clear();
    });
    _scrollToBottom();

    try {
      final data = await ApiClient.instance.postJson('/assistant/chat', {
        'message': text,
        'history': history,
      });
      final tools = ((data['toolsExecuted'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final createdId = data['createdCaseId']?.toString();
      final nextSuggestions = ((data['suggestedPrompts'] as List?) ?? [])
          .map((e) => e.toString())
          .where((s) => s.isNotEmpty)
          .toList();

      if (createdId != null && createdId.isNotEmpty) {
        await caseProvider.loadDashboard();
      } else if (tools.any((t) => t['tool'] == 'run_case_analysis')) {
        await caseProvider.loadDashboard();
      }

      if (!mounted) return;
      setState(() {
        _messages.add(_AssistantMsg(
          role: 'assistant',
          content: (data['reply'] ?? '').toString(),
          tools: tools,
          createdCaseId: createdId,
          aiMode: data['aiMode']?.toString(),
        ));
        if (nextSuggestions.isNotEmpty) {
          _suggestions = nextSuggestions;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    }

    if (mounted) setState(() => _sending = false);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: Row(
          children: [
            const LexoraLogoMark(size: 28),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lexora AI Assistant',
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.navy,
                  ),
                ),
                Text(
                  'Agentic case preparation · Not legal advice',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: LexoraColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: LexoraFeedbackBanner.error(_error!),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: LexoraColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: LexoraColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: LexoraColors.navy,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Planning & running agent tools...',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: LexoraColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final m = _messages[i];
                final isUser = m.role == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.85,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser ? LexoraColors.navy : LexoraColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: isUser ? null : Border.all(color: LexoraColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.tools.isNotEmpty) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: m.tools.map((t) {
                              final ok = t['status'] == 'done';
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: ok ? LexoraColors.successSoft : LexoraColors.warningSoft,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: (ok ? LexoraColors.success : LexoraColors.warning)
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      ok ? Icons.check_circle_outline : Icons.info_outline,
                                      size: 13,
                                      color: ok ? LexoraColors.success : LexoraColors.warning,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        '${t['label'] ?? t['tool']}',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: ok ? LexoraColors.success : LexoraColors.warning,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          m.content,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: isUser ? Colors.white : LexoraColors.textPrimary,
                            height: 1.48,
                          ),
                        ),
                        if (m.createdCaseId != null && m.createdCaseId!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CaseWorkspaceScreen(
                                      caseId: m.createdCaseId!,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.folder_open, size: 16),
                              label: const Text('Open newly created case'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_suggestions.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) => ActionChip(
                  backgroundColor: LexoraColors.goldSoft,
                  side: BorderSide(color: LexoraColors.gold.withValues(alpha: 0.45)),
                  label: Text(
                    _suggestions[idx],
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.navy,
                    ),
                  ),
                  onPressed: _sending ? null : () => _send(_suggestions[idx]),
                ),
              ),
            ),
          const SizedBox(height: 6),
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
                        hintText: 'Ask Lexora AI to check cases, laws, or draft a case...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: LexoraColors.navy),
                    onPressed: _sending ? null : () => _send(),
                    icon: const Icon(Icons.send, color: Colors.white, size: 19),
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
