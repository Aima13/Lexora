import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';

/// Clean, unclustered Lawyer Portal (demo mode pending bar verification).
/// Lawyers ONLY see review requests where clients gave explicit consent.
class LawyerDashboardScreen extends StatefulWidget {
  final VoidCallback onSignedOut;
  const LawyerDashboardScreen({super.key, required this.onSignedOut});

  @override
  State<LawyerDashboardScreen> createState() => _LawyerDashboardScreenState();
}

class _LawyerDashboardScreenState extends State<LawyerDashboardScreen> {
  List<Map<String, dynamic>> _reviews = [];
  bool _loading = true;
  String? _error;
  int _filter = 0; // 0 = Open Requests, 1 = My Reviews

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.getJson('/review-requests');
      final list = ((data['reviews'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (mounted) {
        setState(() {
          _reviews = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) widget.onSignedOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final myId = user?.id ?? '';

    final filtered = _reviews.where((r) {
      final status = r['status']?.toString() ?? '';
      final lawyer = r['lawyerId'];
      final assignedId = lawyer is Map ? (lawyer['_id']?.toString() ?? '') : (lawyer?.toString() ?? '');
      if (_filter == 0) {
        return status == 'pending_assignment' && assignedId.isEmpty;
      }
      return assignedId == myId;
    }).toList();

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: LawWatermarkBackground(
        opacity: 0.04,
        child: SafeArea(
          child: RefreshIndicator(
            color: LexoraColors.gold,
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                // Minimal clean header
                Row(
                  children: [
                    const LexoraLogoMark(size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lawyer Portal',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: LexoraColors.obsidian,
                            ),
                          ),
                          Text(
                            user?.fullName ?? 'Reviewer',
                            style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Log out',
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded, color: LexoraColors.goldBright),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Honest compact demo note
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: LexoraColors.goldSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    'Demo Portal · Shows only client-consented submissions',
                    style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.goldBright, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 16),
                // Clean 2-tab pill switch (unclustered)
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Open Requests')),
                        selected: _filter == 0,
                        selectedColor: LexoraColors.gold,
                        backgroundColor: LexoraColors.surface,
                        side: BorderSide(color: _filter == 0 ? LexoraColors.gold : LexoraColors.border),
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: _filter == 0 ? LexoraColors.onGold : LexoraColors.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _filter = 0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('My Reviews')),
                        selected: _filter == 1,
                        selectedColor: LexoraColors.gold,
                        backgroundColor: LexoraColors.surface,
                        side: BorderSide(color: _filter == 1 ? LexoraColors.gold : LexoraColors.border),
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: _filter == 1 ? LexoraColors.onGold : LexoraColors.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _filter = 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_error != null) ...[
                  LexoraFeedbackBanner.error(_error!),
                  const SizedBox(height: 12),
                ],
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator(color: LexoraColors.gold)),
                  )
                else if (filtered.isEmpty)
                  LexoraSurfaceBox(
                    radius: 14,
                    padding: const EdgeInsets.all(22),
                    child: Text(
                      _filter == 0
                          ? 'No open client review requests right now.'
                          : 'You have not claimed any case reviews yet.',
                      style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
                    ),
                  )
                else
                  ...filtered.map((r) {
                    final caseMap = (r['caseId'] as Map?)?.cast<String, dynamic>() ?? {};
                    final clientMap = (r['userId'] as Map?)?.cast<String, dynamic>() ?? {};
                    final docs = (r['selectedDocuments'] as List?) ?? [];
                    final status = r['status']?.toString() ?? 'pending_assignment';
                    final statusLabel = status == 'completed'
                        ? 'Completed'
                        : status == 'in_review'
                            ? 'In review'
                            : 'Open';
                    final statusColor = status == 'completed'
                        ? LexoraColors.success
                        : status == 'in_review'
                            ? LexoraColors.goldBright
                            : LexoraColors.warning;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LexoraSurfaceBox(
                        radius: 14,
                        padding: const EdgeInsets.all(16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LawyerReviewDetailScreen(reviewId: r['_id'].toString()),
                            ),
                          ).then((_) => _load());
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    caseMap['title']?.toString() ?? 'Submitted Case',
                                    style: GoogleFonts.manrope(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: LexoraColors.obsidian,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: LexoraColors.goldBright),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${(caseMap['category']?.toString() ?? 'case').toUpperCase()} · ${docs.length} shared file(s)'
                              '${clientMap['city']?.toString().isNotEmpty == true ? ' · ${clientMap['city']}' : ''}',
                              style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                            ),
                            const SizedBox(height: 10),
                            StatusDotLabel(label: statusLabel, color: statusColor),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Focused preview of ONE consented review submission.
class LawyerReviewDetailScreen extends StatefulWidget {
  final String reviewId;
  const LawyerReviewDetailScreen({super.key, required this.reviewId});

  @override
  State<LawyerReviewDetailScreen> createState() => _LawyerReviewDetailScreenState();
}

class _LawyerReviewDetailScreenState extends State<LawyerReviewDetailScreen> {
  Map<String, dynamic>? _review;
  Map<String, dynamic>? _sharedCase;
  List<Map<String, dynamic>> _sharedDocs = [];
  Map<String, dynamic>? _report;
  final _commentCtrl = TextEditingController();
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.getJson('/review-requests/${widget.reviewId}');
      if (!mounted) return;
      setState(() {
        _review = (data['review'] as Map?)?.cast<String, dynamic>();
        _sharedCase = (data['sharedCase'] as Map?)?.cast<String, dynamic>();
        _sharedDocs = ((data['sharedDocuments'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _report = (data['latestReport'] as Map?)?.cast<String, dynamic>();
        _commentCtrl.text = _review?['comments']?.toString() ?? '';
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _claim() async {
    setState(() => _busy = true);
    try {
      await ApiClient.instance.postJson('/review-requests/${widget.reviewId}/claim', {});
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Case claimed for review.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitComment(String status) async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Write review notes before saving.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.postJson('/review-requests/${widget.reviewId}/comment', {
        'comments': text,
        'status': status,
      });
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(status == 'completed' ? 'Review marked completed.' : 'Review notes saved.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openSharedFile(String apiPath, String fileName) async {
    try {
      final dir = await getTemporaryDirectory();
      final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final savePath = '${dir.path}/$safeName';
      await ApiClient.instance.downloadToFile('/api$apiPath', savePath);
      await OpenFilex.open(savePath);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open file: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _review?['status']?.toString() ?? 'pending_assignment';
    final isOpen = status == 'pending_assignment';

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Case Preview')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: LexoraColors.gold))
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null) ...[
                    LexoraFeedbackBanner.error(_error!),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    _sharedCase?['title']?.toString() ?? 'Submitted Case',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: LexoraColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${(_sharedCase?['category']?.toString() ?? '').toUpperCase()} · ${_sharedCase?['currency'] ?? 'PKR'} ${_sharedCase?['disputeAmount'] ?? 0}',
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.goldBright, fontWeight: FontWeight.w600),
                  ),
                  if ((_sharedCase?['claimSummary']?.toString() ?? '').isNotEmpty ||
                      (_sharedCase?['description']?.toString() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 16),
                    LexoraSurfaceBox(
                      radius: 14,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shared Summary',
                            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, color: LexoraColors.goldBright),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            (_sharedCase?['claimSummary']?.toString().isNotEmpty == true)
                                ? _sharedCase!['claimSummary'].toString()
                                : _sharedCase!['description'].toString(),
                            style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textPrimary, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if ((_review?['userNotes']?.toString() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 12),
                    LexoraSurfaceBox(
                      radius: 14,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Client Notes',
                            style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: LexoraColors.obsidian),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _review!['userNotes'].toString(),
                            style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Shared Documents (${_sharedDocs.length})',
                    style: GoogleFonts.manrope(fontSize: 14.5, fontWeight: FontWeight.w700, color: LexoraColors.obsidian),
                  ),
                  const SizedBox(height: 8),
                  if (_sharedDocs.isEmpty)
                    LexoraSurfaceBox(
                      radius: 12,
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'No documents attached to this review request.',
                        style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                      ),
                    )
                  else
                    ..._sharedDocs.map(
                      (d) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: LexoraSurfaceBox(
                          radius: 12,
                          padding: const EdgeInsets.all(12),
                          onTap: () => _openSharedFile(
                            '/review-requests/${widget.reviewId}/documents/${d['_id']}/download',
                            d['originalFileName']?.toString() ?? 'document',
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.description_outlined, color: LexoraColors.goldBright, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  d['originalFileName']?.toString() ?? 'Document',
                                  style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.obsidian),
                                ),
                              ),
                              const Icon(Icons.download_rounded, color: LexoraColors.textMuted, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_report != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _openSharedFile(
                        '/review-requests/${widget.reviewId}/report/download',
                        '${_report!['title'] ?? 'lexora_report'}.pdf',
                      ),
                      icon: const Icon(Icons.picture_as_pdf_outlined, color: LexoraColors.goldBright),
                      label: const Text('Preview Shared PDF Report'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (isOpen)
                    ElevatedButton(
                      onPressed: _busy ? null : _claim,
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.onGold),
                            )
                          : const Text('Claim & Start Review'),
                    )
                  else ...[
                    Text(
                      'Review Notes',
                      style: GoogleFonts.manrope(fontSize: 14.5, fontWeight: FontWeight.w700, color: LexoraColors.obsidian),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _commentCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Write clear observations, missing evidence, or suggested next steps...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _busy ? null : () => _submitComment('in_review'),
                            child: const Text('Save Draft'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _busy ? null : () => _submitComment('completed'),
                            child: const Text('Mark Done'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
