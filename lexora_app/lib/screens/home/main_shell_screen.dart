import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import '../cases/case_workspace_screen.dart';
import '../cases/new_case_screen.dart';
import '../documents/global_documents_screen.dart';
import '../monetization/lawyer_review_screen.dart';
import '../monetization/pricing_screen.dart';
import 'lexora_assistant_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  final VoidCallback onSignedOut;
  const MainShellScreen({super.key, required this.onSignedOut});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CaseProvider>().loadDashboard();
      context.read<CaseProvider>().loadAllDocuments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeTab(onOpenCases: () => setState(() => _index = 1)),
      const _MyCasesTab(),
      const GlobalDocumentsScreen(),
      ProfileScreen(onSignedOut: widget.onSignedOut),
    ];

    return Scaffold(
      body: pages[_index],
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              backgroundColor: LexoraColors.navy,
              foregroundColor: Colors.white,
              onPressed: () {
                final caseProvider = context.read<CaseProvider>();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LexoraAssistantScreen()),
                ).then((_) {
                  if (mounted) caseProvider.loadDashboard();
                });
              },
              icon: const Icon(Icons.auto_awesome, color: LexoraColors.gold, size: 20),
              label: Text(
                'Ask AI',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: LexoraColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) {
            setState(() => _index = i);
            if (i == 0 || i == 1) {
              context.read<CaseProvider>().loadDashboard();
            } else if (i == 2) {
              context.read<CaseProvider>().loadAllDocuments();
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.folder_outlined), activeIcon: Icon(Icons.folder), label: 'My Cases'),
            BottomNavigationBarItem(icon: Icon(Icons.description_outlined), activeIcon: Icon(Icons.description), label: 'Documents'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final VoidCallback onOpenCases;
  const _HomeTab({required this.onOpenCases});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final casesProv = context.watch<CaseProvider>();
    final cases = casesProv.cases;
    final primaryCase = cases.isNotEmpty ? cases.first : null;

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.navy,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          children: [
            LexoraBrandHeader(
              markSize: 32,
              fontSize: 18,
              trailing: Stack(
                children: [
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                      );
                    },
                    icon: const Icon(Icons.notifications_none, color: LexoraColors.navy),
                  ),
                  if (casesProv.unreadNotificationCount > 0)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: LexoraColors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '${_greeting()}, ${user?.firstName ?? "there"}',
              style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: LexoraColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user?.planDisplay ?? 'Free plan',
              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
            ),
            const SizedBox(height: 18),
            if (casesProv.error != null) ...[
              LexoraFeedbackBanner.error(casesProv.error!),
              const SizedBox(height: 14),
            ],
            // Primary Hero Navy Card ("Your next step") matching 02_Home.html
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: LexoraColors.navy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your next step',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.gold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    primaryCase != null
                        ? primaryCase.nextActionTitle
                        : 'Prepare a new case',
                    style: GoogleFonts.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    primaryCase != null
                        ? primaryCase.nextActionDescription
                        : 'Start organizing your dispute facts, receipts, and timeline in one clear file.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: LexoraColors.onNavyMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LexoraColors.canvas,
                        foregroundColor: LexoraColors.navy,
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      onPressed: () {
                        if (primaryCase != null) {
                          final initialTab = primaryCase.nextActionRoute == 'documents'
                              ? 1
                              : primaryCase.nextActionRoute == 'analysis'
                                  ? 4
                                  : primaryCase.nextActionRoute == 'report'
                                      ? 5
                                      : 0;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CaseWorkspaceScreen(
                                caseId: primaryCase.id,
                                initialTab: initialTab,
                              ),
                            ),
                          ).then((_) => casesProv.loadDashboard());
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const NewCaseScreen()),
                          ).then((_) => casesProv.loadDashboard());
                        }
                      },
                      child: Text(
                        primaryCase != null ? 'Open case file' : 'Prepare a New Case',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LexoraSurfaceBox(
              color: LexoraColors.goldSoft,
              padding: const EdgeInsets.all(14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LexoraAssistantScreen()),
                ).then((_) => casesProv.loadDashboard());
              },
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LexoraColors.navy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.auto_awesome, color: LexoraColors.gold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lexora AI Assistant',
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.navy,
                          ),
                        ),
                        Text(
                          'Ask questions, inspect cases, search laws & run AI agents',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: LexoraColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: LexoraColors.navy),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(
                  'Active cases',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.navy,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NewCaseScreen()),
                    ).then((_) => casesProv.loadDashboard());
                  },
                  child: Text(
                    '+ New case',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (casesProv.loading && cases.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator(color: LexoraColors.navy)),
              )
            else if (cases.isEmpty)
              LexoraSurfaceBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No cases yet',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: LexoraColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Prepare a new case to organize your facts, documents, and timeline.',
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                    ),
                  ],
                ),
              )
            else
              ...cases.take(4).map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LexoraSurfaceBox(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CaseWorkspaceScreen(caseId: c.id),
                            ),
                          ).then((_) => casesProv.loadDashboard());
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.title,
                                    style: GoogleFonts.manrope(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: LexoraColors.navy,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 18, color: LexoraColors.textMuted),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${c.categoryLabel} · ${c.statusLabel} · ${c.documentCount} doc(s)',
                              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (c.progressPercent / 100).clamp(0.0, 1.0),
                                minHeight: 5,
                                backgroundColor: LexoraColors.border,
                                valueColor: const AlwaysStoppedAnimation(LexoraColors.navy),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${c.completedSteps} of ${c.totalSteps} steps complete',
                              style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 14),
            Text(
              'Services',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: LexoraColors.navy,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LexoraSurfaceBox(
                    padding: const EdgeInsets.all(14),
                    onTap: () {
                      if (primaryCase == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Create a case first to request lawyer review.')),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LawyerReviewScreen(caseId: primaryCase.id),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.gavel_outlined, color: LexoraColors.navy, size: 22),
                        const SizedBox(height: 8),
                        Text(
                          'Lawyer review',
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Share selected files',
                          style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LexoraSurfaceBox(
                    padding: const EdgeInsets.all(14),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PricingScreen()),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.workspace_premium_outlined, color: LexoraColors.gold, size: 22),
                        const SizedBox(height: 8),
                        Text(
                          'Plans & billing',
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'View options',
                          style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MyCasesTab extends StatelessWidget {
  const _MyCasesTab();

  @override
  Widget build(BuildContext context) {
    final casesProv = context.watch<CaseProvider>();
    final cases = casesProv.cases;

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.navy,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          children: [
            Row(
              children: [
                Text(
                  'My Cases',
                  style: GoogleFonts.manrope(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.navy,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'New case',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NewCaseScreen()),
                    ).then((_) => casesProv.loadDashboard());
                  },
                  icon: const Icon(Icons.add_box_outlined, color: LexoraColors.navy),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (cases.isEmpty)
              LexoraSurfaceBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No cases yet',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: LexoraColors.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Create your first dispute file to start AI intake and document analysis.',
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NewCaseScreen()),
                        ).then((_) => casesProv.loadDashboard());
                      },
                      child: const Text('Prepare a New Case'),
                    ),
                  ],
                ),
              )
            else
              ...cases.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LexoraSurfaceBox(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CaseWorkspaceScreen(caseId: c.id)),
                      ).then((_) => casesProv.loadDashboard());
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.title,
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: LexoraColors.navy,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) async {
                                if (v == 'delete') {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Delete case?'),
                                      content: Text('Permanently delete "${c.title}" and its documents?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx, false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx, true),
                                          style: TextButton.styleFrom(foregroundColor: LexoraColors.danger),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await casesProv.deleteCase(c.id);
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'delete', child: Text('Delete case')),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          '${c.categoryLabel} · ${c.currency} ${c.disputeAmount.toStringAsFixed(0)}',
                          style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            StatusDotLabel(
                              label: c.statusLabel,
                              color: c.status == 'report_generated'
                                  ? LexoraColors.success
                                  : c.status == 'needs_information'
                                      ? LexoraColors.warning
                                      : LexoraColors.navyLight,
                            ),
                            const Spacer(),
                            Text(
                              '${c.documentCount} document(s)',
                              style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
