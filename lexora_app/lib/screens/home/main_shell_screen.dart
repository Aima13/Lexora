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
import 'edit_profile_screen.dart';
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
      _HomeTab(
        onOpenCases: () => setState(() => _index = 1),
        onSignedOut: widget.onSignedOut,
      ),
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
  final VoidCallback onSignedOut;
  const _HomeTab({required this.onOpenCases, required this.onSignedOut});

  String _greeting(bool isUrdu) {
    final hour = DateTime.now().hour;
    if (isUrdu) {
      if (hour < 12) return 'صبح بخیر';
      if (hour < 17) return 'دوپہر بخیر';
      return 'شام بخیر';
    }
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openQuickAccountSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LexoraColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: LexoraColors.navy,
                    child: Text(
                      (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Account',
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.navy,
                          ),
                        ),
                        Text(
                          user?.email ?? '',
                          style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: LexoraColors.goldSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_outlined, size: 18, color: LexoraColors.navy),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        user?.planDisplay ?? 'Free plan for 10 days',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: LexoraColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                dense: true,
                leading: const Icon(Icons.edit_outlined, color: LexoraColors.navy),
                title: const Text('Edit profile'),
                subtitle: Text(
                  user?.city.isNotEmpty == true
                      ? '${user!.city} · ${user.accountType == "small_business" ? "Small business" : "Individual"}'
                      : 'Name, phone, city & account type',
                  style: GoogleFonts.inter(fontSize: 11.5),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                  );
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.language, color: LexoraColors.navy),
                title: const Text('Language mode'),
                subtitle: Text(user?.languageDisplay ?? 'English', style: GoogleFonts.inter(fontSize: 11.5)),
                onTap: () {
                  Navigator.pop(ctx);
                  showLanguageModeSheet(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.auto_awesome, color: LexoraColors.gold),
                title: const Text('Lexora AI Assistant'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LexoraAssistantScreen()),
                  );
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.credit_card_outlined, color: LexoraColors.navy),
                title: const Text('Plans & billing'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PricingScreen()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                dense: true,
                leading: const Icon(Icons.logout, color: LexoraColors.danger),
                title: Text(
                  'Log out',
                  style: GoogleFonts.inter(
                    color: LexoraColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await auth.logout();
                  if (context.mounted) {
                    context.read<CaseProvider>().clear();
                    onSignedOut();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isUrdu = user?.isUrdu == true;
    final casesProv = context.watch<CaseProvider>();
    final cases = casesProv.cases;
    final primaryCase = cases.isNotEmpty ? cases.first : null;

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.navy,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 88),
          children: [
            LexoraBrandHeader(
              markSize: 32,
              fontSize: 18,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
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
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _openQuickAccountSheet(context),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: LexoraColors.navy,
                      child: Text(
                        (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '${_greeting(isUrdu)}, ${user?.firstName ?? "there"}',
              style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: LexoraColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: LexoraColors.goldSoft,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    user?.planDisplay ?? 'Free plan for 10 days',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.navy,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => showLanguageModeSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: LexoraColors.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: LexoraColors.border),
                    ),
                    child: Text(
                      user?.languageDisplay ?? 'English',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: LexoraColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ],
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
