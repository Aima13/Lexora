import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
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

/// Real Agentic AI Chatbot with Voice Assistant (Speech-to-Text + Text-to-Speech)
/// backed by `POST /api/assistant/chat`.
class LexoraAssistantScreen extends StatefulWidget {
  const LexoraAssistantScreen({super.key});

  @override
  State<LexoraAssistantScreen> createState() => _LexoraAssistantScreenState();
}

class _LexoraAssistantScreenState extends State<LexoraAssistantScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _speechReady = false;
  bool _isListening = false;
  bool _voiceRepliesEnabled = true;
  bool _isSpeaking = false;

  final List<_AssistantMsg> _messages = [
    _AssistantMsg(
      role: 'assistant',
      content:
          'Hi! I’m your Lexora Agentic AI Assistant. You can type or tap the mic to speak. I can inspect your active cases, search Pakistan legal frameworks, run your case analysis pipeline, or create a new case draft for you.\n\nWhat would you like help with today?',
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
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    try {
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      _tts.setStartHandler(() {
        if (mounted) setState(() => _isSpeaking = true);
      });
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
      });
      _tts.setErrorHandler((_) {
        if (mounted) setState(() => _isSpeaking = false);
      });
    } catch (_) {}

    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (err) {
          if (mounted) {
            setState(() {
              _isListening = false;
              _error = 'Voice input unavailable: ${err.errorMsg}';
            });
          }
        },
      );
      if (mounted) setState(() => _speechReady = available);
    } catch (_) {
      if (mounted) setState(() => _speechReady = false);
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _voiceLocale() {
    final isUrdu = context.read<AuthProvider>().user?.isUrdu == true;
    return isUrdu ? 'ur-PK' : 'en-US';
  }

  Future<void> _speak(String text) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(_voiceLocale());
      final clean = text
          .replaceAll(RegExp(r'[*_`#]'), '')
          .replaceAll('•', ', ');
      await _tts.speak(clean);
    } catch (_) {}
  }

  Future<void> _toggleListen() async {
    setState(() => _error = null);
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    await _tts.stop();

    if (!_speechReady) {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (err) {
          if (mounted) {
            setState(() {
              _isListening = false;
              _error = 'Voice input error: ${err.errorMsg}';
            });
          }
        },
      );
      if (!mounted) return;
      if (!ok) {
        setState(() => _error = 'Microphone permission denied or speech recognition unavailable on this device.');
        return;
      }
      _speechReady = true;
    }

    setState(() => _isListening = true);
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(
        localeId: _voiceLocale().replaceAll('-', '_'),
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _msgCtrl.text = result.recognizedWords;
          _msgCtrl.selection = TextSelection.fromPosition(
            TextPosition(offset: _msgCtrl.text.length),
          );
        });
        if (result.finalResult && _msgCtrl.text.trim().isNotEmpty) {
          setState(() => _isListening = false);
        }
      },
    );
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

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    }
    await _tts.stop();

    if (!mounted) return;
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
      final reply = (data['reply'] ?? '').toString();
      final nextSuggestions = ((data['suggestedPrompts'] as List?) ?? [])
          .map((e) => e.toString())
          .where((s) => s.isNotEmpty)
          .toList();

      if ((createdId != null && createdId.isNotEmpty) ||
          tools.any((t) => t['tool'] == 'run_case_analysis')) {
        await caseProvider.loadDashboard();
      }

      if (!mounted) return;
      setState(() {
        _messages.add(_AssistantMsg(
          role: 'assistant',
          content: reply,
          tools: tools,
          createdCaseId: createdId,
          aiMode: data['aiMode']?.toString(),
        ));
        if (nextSuggestions.isNotEmpty) {
          _suggestions = nextSuggestions;
        }
      });
      if (_voiceRepliesEnabled && reply.isNotEmpty) {
        _speak(reply);
      }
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask AI',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.navy,
                    ),
                  ),
                  Text(
                    _isListening
                        ? 'Listening...'
                        : _isSpeaking
                            ? 'Speaking...'
                            : 'Agentic & voice assistant',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: _isListening ? LexoraColors.danger : LexoraColors.textMuted,
                      fontWeight: _isListening ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _voiceRepliesEnabled ? 'Mute voice replies' : 'Speak replies aloud',
            onPressed: () {
              if (_isSpeaking) _tts.stop();
              setState(() => _voiceRepliesEnabled = !_voiceRepliesEnabled);
            },
            icon: Icon(
              _voiceRepliesEnabled ? Icons.volume_up_outlined : Icons.volume_off_outlined,
              color: _voiceRepliesEnabled ? LexoraColors.navy : LexoraColors.textMuted,
            ),
          ),
        ],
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
                            color: isUser ? LexoraColors.onGold : LexoraColors.textPrimary,
                            height: 1.48,
                          ),
                        ),
                        if (!isUser) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () => _isSpeaking ? _tts.stop() : _speak(m.content),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
                                      size: 15,
                                      color: LexoraColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _isSpeaking ? 'Stop' : 'Listen',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        color: LexoraColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (m.createdCaseId != null && m.createdCaseId!.isNotEmpty) ...[
                          const SizedBox(height: 10),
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
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: const BoxDecoration(
                color: LexoraColors.surface,
                border: Border(top: BorderSide(color: LexoraColors.border)),
              ),
              child: Row(
                children: [
                  IconButton.filled(
                    tooltip: _isListening ? 'Stop listening' : 'Speak your question',
                    style: IconButton.styleFrom(
                      backgroundColor: _isListening ? LexoraColors.danger : LexoraColors.goldSoft,
                    ),
                    onPressed: _sending ? null : _toggleListen,
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: _isListening ? LexoraColors.onGold : LexoraColors.goldBright,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: _isListening
                            ? 'Listening... speak now'
                            : 'Type or tap mic to ask Lexora AI...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: LexoraColors.gold),
                    onPressed: _sending ? null : () => _send(),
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
