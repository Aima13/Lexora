import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../models/lexora_models.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';

class DocumentDetailScreen extends StatefulWidget {
  final LexoraDocument document;
  const DocumentDetailScreen({super.key, required this.document});

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  late LexoraDocument _doc;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _doc = widget.document;
  }

  Future<void> _reanalyze() async {
    setState(() => _busy = true);
    try {
      final updated = await context.read<CaseProvider>().reanalyzeDocument(_doc.id, _doc.caseId);
      setState(() => _doc = updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    setState(() => _busy = false);
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    try {
      await context.read<CaseProvider>().confirmDocument(_doc.id, _doc.caseId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document details confirmed.')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final facts = _doc.extractedFacts;
    final amounts = (facts['amounts'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final dates = (facts['dates'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final names = (facts['names'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final issues = (facts['inconsistencies'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: Text(_doc.categoryLabel),
        actions: [
          IconButton(
            tooltip: 'Reprocess',
            onPressed: _busy ? null : _reanalyze,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          StatusDotLabel(
            label: '${_doc.statusLabel} · OCR: ${_doc.ocrMethod}',
            color: _doc.processingStatus == 'analysis_complete'
                ? LexoraColors.success
                : _doc.processingStatus == 'failed'
                    ? LexoraColors.danger
                    : LexoraColors.warning,
          ),
          const SizedBox(height: 10),
          Text(
            _doc.originalFileName,
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: LexoraColors.navy,
            ),
          ),
          const SizedBox(height: 14),
          if (_doc.aiMode != 'gemini') ...[
            LexoraFeedbackBanner.warning(
              'Extracted via OCR/PDF parser without live Gemini interpretation. Configure GEMINI_API_KEY on the backend for full AI fact extraction.',
            ),
            const SizedBox(height: 14),
          ],
          if (_doc.processingError.isNotEmpty) ...[
            LexoraFeedbackBanner.error(_doc.processingError),
            const SizedBox(height: 14),
          ],
          LexoraSurfaceBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Summary',
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  (facts['summary']?.toString().isNotEmpty == true)
                      ? facts['summary'].toString()
                      : 'No summary extracted yet. Tap Reprocess to analyze.',
                  style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textPrimary, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (amounts.isNotEmpty || dates.isNotEmpty || names.isNotEmpty)
            LexoraSurfaceBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Extracted details',
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (amounts.isNotEmpty) _DetailLine('Amounts', amounts.join(', ')),
                  if (dates.isNotEmpty) _DetailLine('Dates', dates.join(', ')),
                  if (names.isNotEmpty) _DetailLine('Names', names.join(', ')),
                ],
              ),
            ),
          if (issues.isNotEmpty) ...[
            const SizedBox(height: 12),
            LexoraFeedbackBanner.warning(issues.join('\n')),
          ],
          const SizedBox(height: 12),
          if (_doc.extractedText.isNotEmpty)
            LexoraSurfaceBox(
              color: LexoraColors.surfaceWarm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Extracted text (raw)',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _doc.extractedText,
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted, height: 1.45),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy ? null : _confirm,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.onGold),
                  )
                : const Text('Details are correct'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _busy ? null : _reanalyze,
            child: const Text('Reprocess document'),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  const _DetailLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: LexoraColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
