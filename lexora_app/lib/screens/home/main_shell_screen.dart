import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../widgets/law_watermark_background.dart';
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

  void _selectTab(int i) {
    setState(() => _index = i);
    if (i == 0 || i == 1) {
      context.read<CaseProvider>().loadDashboard();
    } else if (i == 2) {
      context.read<CaseProvider>().loadAllDocuments();
    }
  }

  void _openNewCase() {
    final prov = context.read<CaseProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewCaseScreen()),
    ).then((_) {
      if (mounted) prov.loadDashboard();
    });
  }

  void _openAskAi() {
    final prov = context.read<CaseProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LexoraAssistantScreen()),
    ).then((_) {
      if (mounted) prov.loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeTab(
        onOpenCases: () => _selectTab(1),
        onNewCase: _openNewCase,
        onSignedOut: widget.onSignedOut,
      ),
      const _MyCasesTab(),
      const GlobalDocumentsScreen(),
      ProfileScreen(onSignedOut: widget.onSignedOut),
    ];

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: LawWatermarkBackground(
        iconColor: LexoraColors.navy,
        opacity: 0.04,
        child: pages[_index],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              backgroundColor: LexoraColors.navy,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onPressed: _openAskAi,
              icon: const Icon(Icons.auto_awesome, color: LexoraColors.goldBright, size: 18),
              label: Text(
                'Ask AI',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
            )
          : null,
      // Seamless edge-to-edge bottom navigation bar integrated directly into the screen
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: LexoraColors.surface,
          border: Border(top: BorderSide(color: LexoraColors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _NavTabItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  selected: _index == 0,
                  onTap: () => _selectTab(0),
                ),
                _NavTabItem(
                  icon: Icons.folder_outlined,
                  activeIcon: Icons.folder_rounded,
                  label: 'Cases',
                  selected: _index == 1,
                  onTap: () => _selectTab(1),
                ),
                _NavTabItem(
                  icon: Icons.description_outlined,
                  activeIcon: Icons.description_rounded,
                  label: 'Documents',
                  selected: _index == 2,
                  onTap: () => _selectTab(2),
                ),
                _NavTabItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  selected: _index == 3,
                  onTap: () => _selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? LexoraColors.navy : LexoraColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2.5,
              width: selected ? 32 : 0,
              decoration: BoxDecoration(
                color: LexoraColors.gold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Spacer(),
            Icon(selected ? activeIcon : icon, size: 22, color: fg),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final VoidCallback onOpenCases;
  final VoidCallback onNewCase;
  final VoidCallback onSignedOut;

  const _HomeTab({
    required this.onOpenCases,
    required this.onNewCase,
    required this.onSignedOut,
  });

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
                    radius: 23,
                    backgroundColor: LexoraColors.navy,
                    child: Text(
                      (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                      style: GoogleFonts.manrope(
                        color: LexoraColors.goldBright,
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
                            color: LexoraColors.obsidian,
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
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.4)),
                ),
                child: Text(
                  user?.planDisplay ?? 'Free plan for 10 days',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: LexoraColors.obsidian,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                dense: true,
                leading: const Icon(Icons.edit_outlined, color: LexoraColors.navy),
                title: const Text('Edit profile'),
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
                subtitle: Text(user?.languageDisplay ?? 'English'),
                onTap: () {
                  Navigator.pop(ctx);
                  showLanguageModeSheet(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.credit_card_outlined, color: LexoraColors.navy),
                title: const Text('Subscription (EasyPaisa / JazzCash)'),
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
                  style: GoogleFonts.inter(color: LexoraColors.danger, fontWeight: FontWeight.w600),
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
    final totalDocs = cases.fold<int>(0, (sum, c) => sum + c.documentCount);
    final totalGaps = cases.fold<int>(0, (sum, c) => sum + c.pendingMissingCount);

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.navy,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 92),
          children: [
            // Clean Lexora Header Bar
            LexoraBrandHeader(
              markSize: 32,
              fontSize: 17,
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
                        icon: const Icon(Icons.notifications_none_rounded, color: LexoraColors.obsidian),
                      ),
                      if (casesProv.unreadNotificationCount > 0)
                        Positioned(
                          right: 11,
                          top: 11,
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
                          color: LexoraColors.goldBright,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Greeting + Free plan tag on same editorial row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    '${_greeting(isUrdu)}, ${user?.firstName ?? "there"}',
                    style: GoogleFonts.manrope(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.obsidian,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: LexoraColors.goldSoft,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    user?.planDisplay ?? 'Free plan for 10 days',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: LexoraColors.navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (casesProv.error != null) ...[
              LexoraFeedbackBanner.error(casesProv.error!),
              const SizedBox(height: 12),
            ],
            // Original Legal Dossier Card (left Antique Gold spine, crisp architectural navy card)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: LexoraColors.navy,
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                  left: BorderSide(color: LexoraColors.gold, width: 4.5),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.balance_rounded, color: LexoraColors.goldBright, size: 17),
                      const SizedBox(width: 7),
                      Text(
                        primaryCase != null ? 'ACTIVE CASE FILE' : 'CASE PREPARATION',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: LexoraColors.goldBright,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    primaryCase != null
                        ? primaryCase.nextActionTitle
                        : 'Prepare a structured brief before consulting a lawyer.',
                    style: GoogleFonts.manrope(
                      fontSize: 18.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    primaryCase != null
                        ? primaryCase.nextActionDescription
                        : 'Collect facts, analyze agreements and receipts, build a timeline, and export a PDF dossier.',
                    style: GoogleFonts.inter(
                      fontSize: 12.8,
                      color: LexoraColors.onNavyMuted,
                      height: 1.4,
                    ),
                  ),
                  if (primaryCase != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (primaryCase.progressPercent / 100).clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        valueColor: const AlwaysStoppedAnimation(LexoraColors.goldBright),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${primaryCase.completedSteps} of ${primaryCase.totalSteps} milestones ready',
                      style: GoogleFonts.inter(fontSize: 11, color: LexoraColors.onNavyMuted),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LexoraColors.surface,
                        foregroundColor: LexoraColors.obsidian,
                        minimumSize: const Size(156, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                          onNewCase();
                        }
                      },
                      child: Text(
                        primaryCase != null ? 'Open dossier' : 'Start new case',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Unified 3-Column Metrics Strip (distinct legal ledger layout)
            Container(
              decoration: BoxDecoration(
                color: LexoraColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LexoraColors.border),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _LedgerMetric(label: 'Cases', value: '${cases.length}'),
                    const VerticalDivider(width: 1, color: LexoraColors.border),
                    _LedgerMetric(label: 'Documents', value: '$totalDocs'),
                    const VerticalDivider(width: 1, color: LexoraColors.border),
                    _LedgerMetric(
                      label: 'Open Gaps',
                      value: '$totalGaps',
                      valueColor: totalGaps > 0 ? LexoraColors.warning : LexoraColors.success,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Clean 2-column action strip: New Case & Lawyer Review
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    icon: Icons.add_box_outlined,
                    title: 'New case',
                    subtitle: 'Guided intake',
                    onTap: onNewCase,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionTile(
                    icon: Icons.gavel_outlined,
                    title: 'Lawyer review',
                    subtitle: 'Share with consent',
                    onTap: () {
                      if (primaryCase == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Create a case first to request lawyer review.')),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LawyerReviewScreen(caseId: primaryCase.id)),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Recent docket',
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.obsidian,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenCases,
                  child: Text(
                    'View all',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.navyLight,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            if (casesProv.loading && cases.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator(color: LexoraColors.navy)),
              )
            else if (cases.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LexoraColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LexoraColors.border),
                ),
                child: Row(
                  children: [
                    const LexoraLogoMark(size: 36),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your docket is empty',
                            style: GoogleFonts.manrope(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: LexoraColors.obsidian,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap "New case" to begin organizing evidence and timelines.',
                            style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: LexoraColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LexoraColors.border),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < cases.take(4).length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CaseWorkspaceScreen(caseId: cases[i].id)),
                          ).then((_) => casesProv.loadDashboard());
                        },
                        title: Text(
                          cases[i].title,
                          style: GoogleFonts.manrope(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.obsidian,
                          ),
                        ),
                        subtitle: Text(
                          '${cases[i].categoryLabel} · ${cases[i].statusLabel} · ${cases[i].documentCount} doc(s)',
                          style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${cases[i].progressPercent}%',
                              style: GoogleFonts.manrope(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: LexoraColors.navy,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 16, color: LexoraColors.textMuted),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LedgerMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _LedgerMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: valueColor ?? LexoraColors.obsidian,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LexoraColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LexoraColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: LexoraColors.navy, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: LexoraColors.obsidian,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(fontSize: 11, color: LexoraColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                Text(
                  'My Cases',
                  style: GoogleFonts.manrope(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.obsidian,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NewCaseScreen()),
                    ).then((_) => casesProv.loadDashboard());
                  },
                  icon: const Icon(Icons.add, size: 18, color: LexoraColors.navy),
                  label: Text(
                    'New case',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: LexoraColors.navy),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (cases.isEmpty)
              LexoraSurfaceBox(
                radius: 12,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No cases yet',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: LexoraColors.obsidian,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Start your first case file to organize facts, evidence, and timelines.',
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                    ),
                  ],
                ),
              )
            else
              ...cases.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: LexoraSurfaceBox(
                    radius: 12,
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
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: LexoraColors.obsidian,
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
                                      content: Text('Permanently delete "${c.title}"?'),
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
                              '${c.documentCount} doc(s)',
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
