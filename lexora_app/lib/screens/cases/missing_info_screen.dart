import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';

/// Targeted follow-up questions & missing documents screen (`18_Missing.html`).
class MissingInfoScreen extends StatefulWidget {
  final String caseId;
  const MissingInfoScreen({super.key, required this.caseId});

  @override
  State<MissingInfoScreen> createState() => _MissingInfoScreenState();
}

class _MissingInfoScreenState extends State<MissingInfoScreen> {
  Future<void> _answerDialog(String questionId, String question) async {
    final ctrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Answer question'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question, style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Write what you recall...'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true && mounted) {
      await context.read<CaseProvider>().answerMissingQuestion(
            caseId: widget.caseId,
            questionId: questionId,
            status: 'answered',
            answer: ctrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final caseProv = context.watch<CaseProvider>();
    final items = caseProv.activeCase?.missingQuestions ?? [];

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Missing information')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'A few things would help',
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: LexoraColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add what you can. It’s fine if something isn’t available.',
            style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
          ),
          const SizedBox(height: 18),
          if (items.isEmpty)
            LexoraSurfaceBox(
              child: Text(
                'No open missing items right now. Run AI analysis after adding documents to check for gaps.',
                style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
              ),
            )
          else
            ...items.map(
              (q) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LexoraSurfaceBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusDotLabel(
                        label: q.type == 'document' ? 'Missing document' : 'Follow-up question',
                        color: q.status == 'answered'
                            ? LexoraColors.success
                            : q.status == 'pending'
                                ? LexoraColors.warning
                                : LexoraColors.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.question,
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.navy,
                        ),
                      ),
                      if (q.reason.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          q.reason,
                          style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                        ),
                      ],
                      if (q.answer.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        LexoraFeedbackBanner.success('Your answer: ${q.answer}'),
                      ],
                      if (q.status == 'pending') ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                                onPressed: () => _answerDialog(q.id, q.question),
                                child: const Text('Answer'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => caseProv.answerMissingQuestion(
                                caseId: widget.caseId,
                                questionId: q.id,
                                status: 'unavailable',
                              ),
                              child: const Text('Not available'),
                            ),
                            TextButton(
                              onPressed: () => caseProv.answerMissingQuestion(
                                caseId: widget.caseId,
                                questionId: q.id,
                                status: 'skipped',
                              ),
                              child: const Text('Skip'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
