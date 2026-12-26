import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../models/lexora_models.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import '../documents/global_documents_screen.dart';
import '../monetization/lawyer_review_screen.dart';
import 'intake_chat_screen.dart';
import 'missing_info_screen.dart';

/// Complete 6-tab Case Workspace faithful to `04_Documents`, `05_Evidence`,
/// `06_Timeline`, `16_Overview`, `19_Analysis`, `20_Report`.
class CaseWorkspaceScreen extends StatefulWidget {
  final String caseId;
  final int initialTab;

  const CaseWorkspaceScreen({
    super.key,
    required this.caseId,
    this.initialTab = 0,
  });

  @override
  State<CaseWorkspaceScreen> createState() => _CaseWorkspaceScreenState();
}

class _CaseWorkspaceScreenState extends State<CaseWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _uploading = false;
  bool _downloadingReport = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 6, vsync: this, initialIndex: widget.initialTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CaseProvider>().loadCaseDetail(widget.caseId);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _uploadDoc(String source) async {
    String? filePath;
    String? fileName;
    if (source == 'camera') {
      final img = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
      if (img != null) {
        filePath = img.path;
        fileName = img.name;
      }
    } else {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'txt'],
      );
      if (result != null && result.files.single.path != null) {
        filePath = result.files.single.path!;
        fileName = result.files.single.name;
      }
    }
    if (filePath == null || fileName == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      await context.read<CaseProvider>().uploadDocument(
            caseId: widget.caseId,
            filePath: filePath,
            fileName: fileName,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploaded & processed "$fileName".')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
    }
    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _downloadAndOpenPdf(LexoraReport report, {bool share = false}) async {
    setState(() => _downloadingReport = true);
    try {
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/Lexora-Report-${report.id}.pdf';
      await ApiClient.instance.downloadToFile(report.reportUrl, savePath);
      if (share) {
        await Share.shareXFiles([XFile(savePath)], text: report.title);
      } else {
        await OpenFilex.open(savePath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open PDF: $e')),
        );
      }
    }
    if (mounted) setState(() => _downloadingReport = false);
  }

  Future<void> _editTimelineDialog(LexoraTimelineEvent ev) async {
    final dateCtrl = TextEditingController(text: ev.eventDate);
    final titleCtrl = TextEditingController(text: ev.title);
    final descCtrl = TextEditingController(text: ev.description);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Correct timeline event'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date')),
              const SizedBox(height: 10),
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Event')),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true && mounted) {
      await context.read<CaseProvider>().updateTimelineEvent(
            caseId: widget.caseId,
            eventId: ev.id,
            eventDate: dateCtrl.text.trim(),
            title: titleCtrl.text.trim(),
            description: descCtrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CaseProvider>();
    final c = prov.activeCase;

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: Text(
          c?.title ?? 'Case workspace',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'AI Intake Chat',
            onPressed: c == null
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => IntakeChatScreen(caseId: c.id, caseTitle: c.title),
                      ),
                    ).then((_) => prov.loadCaseDetail(widget.caseId));
                  },
            icon: const Icon(Icons.chat_bubble_outline),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: LexoraColors.navy,
          unselectedLabelColor: LexoraColors.textMuted,
          indicatorColor: LexoraColors.navy,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Documents'),
            Tab(text: 'Timeline'),
            Tab(text: 'Evidence'),
            Tab(text: 'Analysis'),
            Tab(text: 'Report'),
          ],
        ),
      ),
      body: prov.loading && c == null
          ? const Center(child: CircularProgressIndicator(color: LexoraColors.navy))
          : c == null
              ? Center(child: Text(prov.error ?? 'Case could not be loaded.'))
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _buildOverview(c, prov),
                    _buildDocuments(prov),
                    _buildTimeline(prov),
                    _buildEvidence(prov),
                    _buildAnalysis(c, prov),
                    _buildReport(c, prov),
                  ],
                ),
    );
  }

  Widget _buildOverview(LexoraCase c, CaseProvider prov) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${c.categoryLabel} · ${c.statusLabel} · ${c.completedSteps} of ${c.totalSteps} steps',
          style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
        ),
        const SizedBox(height: 12),
        LexoraSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _KvRow('Amount', '${c.currency} ${c.disputeAmount.toStringAsFixed(0)}'),
              _KvRow('Time period', c.timePeriod.isEmpty ? 'Not added yet' : c.timePeriod),
              _KvRow('Outcome', c.desiredOutcome.isEmpty ? 'Not added yet' : c.desiredOutcome),
              if (c.parties.isNotEmpty)
                _KvRow(
                  'Parties',
                  c.parties.map((p) => '${p['name'] ?? "Party"} (${p['role'] ?? ""})').join(', '),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LexoraSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Case summary',
                style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
              ),
              const SizedBox(height: 6),
              Text(
                c.claimSummary.isNotEmpty ? c.claimSummary : c.description,
                style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textPrimary, height: 1.5),
              ),
            ],
          ),
        ),
        if (c.pendingMissingCount > 0) ...[
          const SizedBox(height: 14),
          LexoraSurfaceBox(
            color: LexoraColors.warningSoft,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MissingInfoScreen(caseId: c.id)),
              );
            },
            child: Row(
              children: [
                const Icon(Icons.help_outline, color: LexoraColors.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${c.pendingMissingCount} follow-up item(s) could strengthen your file.',
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: LexoraColors.warning),
                  ),
                ),
                const Icon(Icons.chevron_right, color: LexoraColors.warning),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: prov.analyzing ? null : () => prov.runAnalysisPipeline(c.id),
          icon: prov.analyzing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.onGold),
                )
              : const Icon(Icons.auto_awesome, size: 18),
          label: Text(prov.analyzing ? 'Running Lexora agents...' : 'Run AI Case Analysis'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => IntakeChatScreen(caseId: c.id, caseTitle: c.title),
              ),
            ).then((_) => prov.loadCaseDetail(c.id));
          },
          icon: const Icon(Icons.chat_bubble_outline, size: 18),
          label: const Text('Continue AI intake conversation'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LawyerReviewScreen(caseId: c.id)),
            );
          },
          icon: const Icon(Icons.gavel_outlined, size: 18),
          label: const Text('Request lawyer review'),
        ),
      ],
    );
  }

  Widget _buildDocuments(CaseProvider prov) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _uploading ? null : () => _uploadDoc('file'),
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Upload PDF / image'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _uploading ? null : () => _uploadDoc('camera'),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('Scan photo'),
              ),
            ),
          ],
        ),
        if (_uploading) ...[
          const SizedBox(height: 12),
          LexoraFeedbackBanner.info('Uploading and analyzing document...'),
        ],
        const SizedBox(height: 16),
        if (prov.activeDocuments.isEmpty)
          LexoraSurfaceBox(
            child: Text(
              'No documents attached to this case yet. Upload agreements, receipts, or WhatsApp screenshots.',
              style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
            ),
          )
        else
          ...prov.activeDocuments.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DocumentTile(
                doc: d,
                onChanged: () => prov.loadCaseDetail(widget.caseId),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTimeline(CaseProvider prov) {
    final events = prov.activeTimeline;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (events.isEmpty)
          LexoraSurfaceBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Timeline not generated yet',
                  style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
                ),
                const SizedBox(height: 6),
                Text(
                  'Run AI Case Analysis from Overview to reconstruct your chronological timeline from statements and documents.',
                  style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                ),
              ],
            ),
          )
        else
          ...events.map((ev) {
            final color = ev.verificationStatus == 'conflicting'
                ? LexoraColors.danger
                : ev.verificationStatus == 'supported' || ev.verificationStatus == 'user_confirmed'
                    ? LexoraColors.success
                    : LexoraColors.warning;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LexoraSurfaceBox(
                onTap: () => _editTimelineDialog(ev),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          ev.eventDate,
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.edit_outlined, size: 15, color: LexoraColors.textMuted),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ev.title,
                      style: GoogleFonts.manrope(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: LexoraColors.navy,
                      ),
                    ),
                    if (ev.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ev.description,
                        style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textPrimary),
                      ),
                    ],
                    const SizedBox(height: 8),
                    StatusDotLabel(
                      label: '${ev.sourceReferences.join(", ")} (${ev.verificationStatus.replaceAll("_", " ")})',
                      color: color,
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildEvidence(CaseProvider prov) {
    final items = prov.activeEvidence;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (items.isEmpty)
          LexoraSurfaceBox(
            child: Text(
              'No evidence links yet. Upload documents and run AI Case Analysis to map claims to supporting records.',
              style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
            ),
          )
        else
          ...items.map((e) {
            final color = e.relevance == 'missing' || e.relevance == 'conflicting'
                ? LexoraColors.danger
                : e.verificationStatus == 'supported'
                    ? LexoraColors.success
                    : LexoraColors.warning;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LexoraSurfaceBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusDotLabel(
                      label: e.relevance == 'missing'
                          ? 'Missing evidence'
                          : e.verificationStatus == 'supported'
                              ? 'Supported by uploaded documents'
                              : 'Needs your verification',
                      color: color,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.claimText,
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: LexoraColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.description,
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                    ),
                    if (e.sourceReference.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Source: ${e.sourceReference}',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: LexoraColors.navyLight),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildAnalysis(LexoraCase c, CaseProvider prov) {
    final a = c.analysis;
    final conflicts = (a['conflicts'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final legal = (a['legalResearch'] as Map?)?.cast<String, dynamic>() ?? {};
    final sources = (legal['sources'] as List?)?.cast<Map>() ?? [];
    final aiMode = a['aiMode']?.toString() ?? 'unconfigured';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (prov.aiNotice != null) ...[
          LexoraFeedbackBanner.warning(prov.aiNotice!),
          const SizedBox(height: 12),
        ] else if (aiMode != 'gemini' && a['generatedAt'] != null) ...[
          LexoraFeedbackBanner.info(
            'Deterministic case analysis active (Gemini API key not configured).',
          ),
          const SizedBox(height: 12),
        ],
        _AnalysisBlock(
          title: 'You told us',
          body: (a['userStatementsSummary']?.toString().isNotEmpty == true)
              ? a['userStatementsSummary'].toString()
              : c.description,
        ),
        const SizedBox(height: 12),
        _AnalysisBlock(
          title: 'From your documents',
          body: (a['documentFactsSummary']?.toString().isNotEmpty == true)
              ? a['documentFactsSummary'].toString()
              : 'Run analysis after uploading documents to summarize documentary facts.',
        ),
        const SizedBox(height: 12),
        _AnalysisBlock(
          title: 'Lexora’s interpretation, not a legal finding',
          body: (a['interpretation']?.toString().isNotEmpty == true)
              ? a['interpretation'].toString()
              : 'Analysis has not been run yet.',
        ),
        if (conflicts.isNotEmpty) ...[
          const SizedBox(height: 12),
          LexoraFeedbackBanner.error('Conflicts flagged:\n• ${conflicts.join('\n• ')}'),
        ],
        const SizedBox(height: 12),
        LexoraSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Legal sources',
                style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
              ),
              const SizedBox(height: 6),
              Text(
                legal['summary']?.toString() ??
                    'No verified citation shown until checked against official statutes.',
                style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
              ),
              ...sources.map((s) => Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s['title']?.toString() ?? '',
                          style: GoogleFonts.manrope(fontSize: 13.5, fontWeight: FontWeight.w800, color: LexoraColors.navy),
                        ),
                        Text(
                          s['excerpt']?.toString() ?? '',
                          style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textPrimary),
                        ),
                        Text(
                          s['verificationNote']?.toString() ?? '',
                          style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.warning),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (prov.activeAgentTasks.isNotEmpty) ...[
          Text(
            'Agent workflow log',
            style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
          ),
          const SizedBox(height: 8),
          LexoraSurfaceBox(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: prov.activeAgentTasks.take(8).map((t) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 16, color: LexoraColors.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t['agentType'].toString().replaceAll('_', ' '),
                          style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textPrimary),
                        ),
                      ),
                      Text(
                        t['status'].toString(),
                        style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
        ElevatedButton(
          onPressed: prov.analyzing ? null : () => prov.runAnalysisPipeline(c.id),
          child: Text(prov.analyzing ? 'Analyzing...' : 'Re-run AI Analysis'),
        ),
      ],
    );
  }

  Widget _buildReport(LexoraCase c, CaseProvider prov) {
    final latest = prov.activeReports.isNotEmpty ? prov.activeReports.first : null;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (latest != null) ...[
          LexoraSurfaceBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LexoraBrandHeader(markSize: 28, fontSize: 16),
                const SizedBox(height: 12),
                Text(
                  'Case preparation report',
                  style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: LexoraColors.navy),
                ),
                Text(
                  '${c.title} · Validation: ${latest.validationStatus.replaceAll("_", " ")}',
                  style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                ),
                const Divider(height: 22),
                _ReportSection('Summary', latest.content['summary']?.toString() ?? c.description),
                _ReportSection(
                  'Timeline',
                  '${latest.content['timelineCount'] ?? 0} event(s), ${latest.content['conflictingCount'] ?? 0} date(s) to confirm',
                ),
                _ReportSection(
                  'Evidence index',
                  ((latest.content['evidenceIndex'] as List?) ?? [])
                      .map((e) => '${e['exhibit']}: ${e['name']}')
                      .join('\n'),
                ),
                _ReportSection(
                  'Missing',
                  ((latest.content['missingItems'] as List?) ?? []).join('\n'),
                ),
                if (latest.validationNotes.isNotEmpty)
                  LexoraFeedbackBanner.warning(latest.validationNotes.join('\n')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _downloadingReport ? null : () => _downloadAndOpenPdf(latest),
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: Text(_downloadingReport ? 'Downloading PDF...' : 'Preview / Download PDF'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _downloadingReport ? null : () => _downloadAndOpenPdf(latest, share: true),
            icon: const Icon(Icons.share_outlined, size: 18),
            label: const Text('Share report PDF'),
          ),
          const SizedBox(height: 10),
        ] else
          LexoraSurfaceBox(
            child: Text(
              'No report generated yet. Tap below to validate your case file and export a structured PDF brief.',
              style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
            ),
          ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: latest != null
              ? ElevatedButton.styleFrom(backgroundColor: LexoraColors.navyLight)
              : null,
          onPressed: prov.loading
              ? null
              : () async {
                  try {
                    await prov.generateReport(c.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Case preparation report generated.')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  }
                },
          child: Text(latest != null ? 'Regenerate report' : 'Generate Case Report PDF'),
        ),
      ],
    );
  }
}

class _KvRow extends StatelessWidget {
  final String k;
  final String v;
  const _KvRow(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(k, style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted)),
          ),
          Expanded(
            child: Text(
              v,
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: LexoraColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisBlock extends StatelessWidget {
  final String title;
  final String body;
  const _AnalysisBlock({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return LexoraSurfaceBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800, color: LexoraColors.navy),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ReportSection extends StatelessWidget {
  final String title;
  final String body;
  const _ReportSection(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    if (body.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w800, color: LexoraColors.navy),
          ),
          const SizedBox(height: 3),
          Text(
            body,
            style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted, height: 1.45),
          ),
        ],
      ),
    );
  }
}
