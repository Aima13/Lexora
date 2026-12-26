import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';

/// Real Admin Console unlocked via 7-tap in Profile → Settings + server-verified passcode.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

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
      final res = await ApiClient.instance.getJson('/admin/overview');
      setState(() => _data = res);
    } catch (e) {
      setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _updateReviewStatus(String reviewId, String currentStatus) async {
    final commentCtrl = TextEditingController();
    String selected = currentStatus;
    final statuses = [
      'pending_assignment',
      'assigned',
      'in_review',
      'completed',
      'cancelled',
    ];

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Update review request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selected,
                decoration: const InputDecoration(labelText: 'Status'),
                items: statuses
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.replaceAll('_', ' ')),
                        ))
                    .toList(),
                onChanged: (v) => setDlg(() => selected = v ?? selected),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Admin / Reviewer note',
                  hintText: 'Add status note...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (save == true) {
      try {
        await ApiClient.instance.putJson('/admin/reviews/$reviewId', {
          'status': selected,
          if (commentCtrl.text.trim().isNotEmpty) 'comments': commentCtrl.text.trim(),
        });
        await _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = (_data?['stats'] as Map?)?.cast<String, dynamic>() ?? {};
    final users = ((_data?['users'] as List?) ?? []).cast<Map>();
    final cases = ((_data?['cases'] as List?) ?? []).cast<Map>();
    final reviews = ((_data?['reviews'] as List?) ?? []).cast<Map>();
    final payments = ((_data?['payments'] as List?) ?? []).cast<Map>();

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: LexoraColors.obsidian,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'ADMIN',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: LexoraColors.goldBright,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('Lexora Console'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: LawWatermarkBackground(
        opacity: 0.04,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: LexoraColors.navy))
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: LexoraFeedbackBanner.error(_error!),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      children: [
                        // Bento KPI grid
                        Row(
                          children: [
                            Expanded(
                              child: _KpiCard(
                                label: 'total users',
                                value: '${stats['users'] ?? 0}',
                                bg: LexoraColors.surface,
                                fg: LexoraColors.obsidian,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _KpiCard(
                                label: 'total cases',
                                value: '${stats['cases'] ?? 0}',
                                bg: LexoraColors.goldBright,
                                fg: LexoraColors.obsidian,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _KpiCard(
                                label: 'documents',
                                value: '${stats['documents'] ?? 0}',
                                bg: LexoraColors.obsidian,
                                fg: Colors.white,
                                subColor: LexoraColors.onNavyMuted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _KpiCard(
                                label: 'pending reviews',
                                value: '${stats['pendingReviews'] ?? 0}',
                                bg: LexoraColors.surface,
                                fg: LexoraColors.obsidian,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LexoraSurfaceBox(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.payments_outlined, color: LexoraColors.navy),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Sandbox revenue (${stats['reports'] ?? 0} reports)',
                                  style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                                ),
                              ),
                              Text(
                                'Rs. ${stats['sandboxRevenuePkr'] ?? 0}',
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: LexoraColors.obsidian,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        _SectionTitle('Lawyer Review Requests (${reviews.length})'),
                        const SizedBox(height: 8),
                        if (reviews.isEmpty)
                          const LexoraSurfaceBox(child: Text('No review requests yet.'))
                        else
                          ...reviews.map((r) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: LexoraSurfaceBox(
                                  onTap: () => _updateReviewStatus(
                                    r['id'].toString(),
                                    r['status'].toString(),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r['caseTitle'].toString(),
                                        style: GoogleFonts.manrope(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5,
                                          color: LexoraColors.obsidian,
                                        ),
                                      ),
                                      Text(
                                        '${r['userName']} · ${r['status'].toString().replaceAll("_", " ")}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          color: LexoraColors.textMuted,
                                        ),
                                      ),
                                      if ((r['comments'] ?? '').toString().isNotEmpty)
                                        Text(
                                          'Note: ${r['comments']}',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: LexoraColors.navyLight,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              )),
                        const SizedBox(height: 16),
                        _SectionTitle('Users (${users.length})'),
                        const SizedBox(height: 8),
                        LexoraSurfaceBox(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: users.map((u) {
                              return ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 17,
                                  backgroundColor: u['role'] == 'admin'
                                      ? LexoraColors.goldBright
                                      : LexoraColors.navy,
                                  child: Text(
                                    (u['fullName'].toString().isNotEmpty
                                            ? u['fullName'].toString()[0]
                                            : 'U')
                                        .toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: u['role'] == 'admin'
                                          ? LexoraColors.obsidian
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  u['fullName'].toString(),
                                  style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13.5),
                                ),
                                subtitle: Text(
                                  '${u['email']} · ${u['plan']}',
                                  style: GoogleFonts.inter(fontSize: 11.5),
                                ),
                                trailing: Text(
                                  u['role'].toString().toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: u['role'] == 'admin'
                                        ? LexoraColors.warning
                                        : LexoraColors.textMuted,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _SectionTitle('Recent Cases (${cases.length})'),
                        const SizedBox(height: 8),
                        LexoraSurfaceBox(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: cases.map((c) {
                              return ListTile(
                                dense: true,
                                title: Text(
                                  c['title'].toString(),
                                  style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13.5),
                                ),
                                subtitle: Text(
                                  '${c['ownerName']} · ${c['category']} · ${c['status'].toString().replaceAll("_", " ")}',
                                  style: GoogleFonts.inter(fontSize: 11.5),
                                ),
                                trailing: Text(
                                  '${c['currency']} ${c['disputeAmount']}',
                                  style: GoogleFonts.manrope(fontWeight: FontWeight.w800, fontSize: 12),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        if (payments.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _SectionTitle('Payment Proofs (${payments.length})'),
                          const SizedBox(height: 8),
                          ...payments.map((p) {
                            final st = p['status'].toString();
                            final pending = st == 'pending_verification';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: LexoraSurfaceBox(
                                radius: 14,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${p['planLabel']} · ${p['paymentMethod'].toString().toUpperCase()}',
                                            style: GoogleFonts.manrope(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                              color: LexoraColors.obsidian,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Rs. ${p['amount']}',
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w800,
                                            color: LexoraColors.navy,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${p['userName']} · Ref: ${p['providerReference']}',
                                      style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                                    ),
                                    if ((p['transactionId'] ?? '').toString().isNotEmpty)
                                      Text(
                                        'TRX ID: ${p['transactionId']}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: LexoraColors.obsidian,
                                        ),
                                      ),
                                    Text(
                                      'Status: ${st.replaceAll("_", " ")}',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: pending
                                            ? LexoraColors.warning
                                            : st == 'approved'
                                                ? LexoraColors.success
                                                : LexoraColors.danger,
                                      ),
                                    ),
                                    if (pending) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: LexoraColors.success,
                                                minimumSize: const Size(0, 38),
                                              ),
                                              onPressed: () async {
                                                await ApiClient.instance.putJson(
                                                  '/admin/payments/${p['id']}',
                                                  {'status': 'approved'},
                                                );
                                                await _load();
                                              },
                                              child: const Text('Approve'),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: OutlinedButton(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: LexoraColors.danger,
                                                minimumSize: const Size(0, 38),
                                              ),
                                              onPressed: () async {
                                                await ApiClient.instance.putJson(
                                                  '/admin/payments/${p['id']}',
                                                  {'status': 'rejected'},
                                                );
                                                await _load();
                                              },
                                              child: const Text('Reject'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color fg;
  final Color? subColor;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
    this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: LexoraColors.obsidian.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: fg,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: subColor ?? fg.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: LexoraColors.obsidian,
      ),
    );
  }
}
