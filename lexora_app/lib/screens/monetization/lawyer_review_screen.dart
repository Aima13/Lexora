import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';

/// Lawyer Review request flow matching `21_Lawyer.html`.
class LawyerReviewScreen extends StatefulWidget {
  final String caseId;
  const LawyerReviewScreen({super.key, required this.caseId});

  @override
  State<LawyerReviewScreen> createState() => _LawyerReviewScreenState();
}

class _LawyerReviewScreenState extends State<LawyerReviewScreen> {
  final Set<String> _selectedDocIds = {};
  bool _includeSummary = true;
  bool _consent = false;
  bool _submitting = false;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<CaseProvider>().loadCaseDetail(widget.caseId);
      if (mounted) {
        final docs = context.read<CaseProvider>().activeDocuments;
        setState(() {
          for (final d in docs) {
            _selectedDocIds.add(d.id);
          }
        });
      }
    });
  }

  Future<void> _submit() async {
    if (!_consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please give consent to share selected files.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final res = await ApiClient.instance.postJson(
        '/cases/${widget.caseId}/review-request',
        {
          'serviceType': 'written_review',
          'selectedDocuments': _selectedDocIds.toList(),
          'includeCaseSummary': _includeSummary,
          'includeReport': true,
          'consent': _consent,
        },
      );
      setState(() => _statusMsg = res['message']?.toString() ?? 'Request submitted.');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final docs = context.watch<CaseProvider>().activeDocuments;

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Lawyer review')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'A lawyer reads your case file and notes gaps and next steps.',
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: LexoraColors.navy,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          LexoraFeedbackBanner.info(
            'Demonstration service: real lawyer onboarding is pending. Requests are saved to the database with status "pending assignment".',
          ),
          const SizedBox(height: 18),
          Text(
            'Choose what to share',
            style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
          ),
          const SizedBox(height: 8),
          LexoraSurfaceBox(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                CheckboxListTile(
                  value: _includeSummary,
                  activeColor: LexoraColors.navy,
                  title: const Text('Case summary & timeline'),
                  onChanged: (v) => setState(() => _includeSummary = v ?? true),
                ),
                ...docs.map((d) => CheckboxListTile(
                      value: _selectedDocIds.contains(d.id),
                      activeColor: LexoraColors.navy,
                      title: Text(d.originalFileName),
                      subtitle: Text(d.categoryLabel),
                      onChanged: (v) {
                        setState(() {
                          if (v == true) {
                            _selectedDocIds.add(d.id);
                          } else {
                            _selectedDocIds.remove(d.id);
                          }
                        });
                      },
                    )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LexoraSurfaceBox(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Written review',
                        style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
                      ),
                      Text(
                        'Sample fee · pending live onboarding',
                        style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Rs. 3,500',
                  style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w800, color: LexoraColors.navy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: _consent,
            contentPadding: EdgeInsets.zero,
            activeColor: LexoraColors.navy,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'I consent to share the selected case files for review.',
              style: GoogleFonts.inter(fontSize: 13),
            ),
            onChanged: (v) => setState(() => _consent = v ?? false),
          ),
          if (_statusMsg != null) ...[
            const SizedBox(height: 10),
            LexoraFeedbackBanner.success(_statusMsg!),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.onGold),
                  )
                : const Text('Submit Review Request'),
          ),
        ],
      ),
    );
  }
}
