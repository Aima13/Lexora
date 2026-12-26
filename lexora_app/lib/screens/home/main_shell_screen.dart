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
        onAskAi: _openAskAi,
        onSignedOut: widget.onSignedOut,
      ),
      const _MyCasesTab(),
      const GlobalDocumentsScreen(),
      ProfileScreen(onSignedOut: widget.onSignedOut),
    ];

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      extendBody: true,
      body: LawWatermarkBackground(
        iconColor: LexoraColors.navy,
        opacity: 0.045,
        child: pages[_index],
      ),
      floatingActionButton: _index == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 76),
              child: FloatingActionButton.extended(
                backgroundColor: LexoraColors.obsidian,
                foregroundColor: Colors.white,
                elevation: 6,
                shape: const StadiumBorder(),
                onPressed: _openAskAi,
                icon: const Icon(Icons.auto_awesome, color: LexoraColors.goldBright, size: 18),
                label: Text(
                  'Ask AI',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
              ),
            )
          : null,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: LexoraColors.obsidian,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: LexoraColors.obsidian.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _DockIcon(
                  icon: Icons.home_rounded,
                  selected: _index == 0,
                  tooltip: 'Home',
                  onTap: () => _selectTab(0),
                ),
                _DockIcon(
                  icon: Icons.folder_outlined,
                  selected: _index == 1,
                  tooltip: 'My Cases',
                  onTap: () => _selectTab(1),
                ),
                // Center popping Champagne-Gold "+" CTA button
                GestureDetector(
                  onTap: _openNewCase,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: LexoraColors.goldBright,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: LexoraColors.gold.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: LexoraColors.obsidian,
                      size: 30,
                    ),
                  ),
                ),
                _DockIcon(
                  icon: Icons.description_outlined,
                  selected: _index == 2,
                  tooltip: 'Documents',
                  onTap: () => _selectTab(2),
                ),
                _DockIcon(
                  icon: Icons.person_outline_rounded,
                  selected: _index == 3,
                  tooltip: 'Profile',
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

class _DockIcon extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  const _DockIcon({
    required this.icon,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 25,
        color: selected ? LexoraColors.goldBright : const Color(0xFFB5C1D6),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final VoidCallback onOpenCases;
  final VoidCallback onNewCase;
  final VoidCallback onAskAi;
  final VoidCallback onSignedOut;

  const _HomeTab({
    required this.onOpenCases,
    required this.onNewCase,
    required this.onAskAi,
    required this.onSignedOut,
  });

  String _greeting(bool isUrdu) {
    final hour = DateTime.now().hour;
    if (isUrdu) {
      if (hour < 12) return 'صبح بخیر';
      if (hour < 17) return 'دوپہر بخیر';
      return 'شام بخیر';
    }
    if (hour < 12) return 'Hey';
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                    radius: 25,
                    backgroundColor: LexoraColors.goldBright,
                    child: Text(
                      (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                      style: GoogleFonts.manrope(
                        color: LexoraColors.obsidian,
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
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
                            fontSize: 16.5,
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: LexoraColors.goldSoft,
                  borderRadius: BorderRadius.circular(14),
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
                          color: LexoraColors.obsidian,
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

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.navy,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
          children: [
            // Top bar: Greeting + mini brand on left, Notifications + circular avatar on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting(isUrdu)}, ${user?.firstName ?? "there"}',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: LexoraColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isUrdu ? 'اپنا کیس مضبوط بنائیں۔' : 'Make your case\nlawyer-ready.',
                        style: GoogleFonts.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.obsidian,
                          letterSpacing: -0.6,
                          height: 1.12,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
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
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => _openQuickAccountSheet(context),
                      child: CircleAvatar(
                        radius: 23,
                        backgroundColor: LexoraColors.obsidian,
                        child: Text(
                          (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                          style: GoogleFonts.manrope(
                            color: LexoraColors.goldBright,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: LexoraColors.goldSoft,
                  borderRadius: BorderRadius.circular(20),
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
            ),
            const SizedBox(height: 18),
            if (casesProv.error != null) ...[
              LexoraFeedbackBanner.error(casesProv.error!),
              const SizedBox(height: 14),
            ],
            // Vibrant Bento Hero Card inspired by screenshot 1 (Royal Navy + decorative circles + champagne gold pill)
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: LexoraColors.navy,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: LexoraColors.navy.withValues(alpha: 0.24),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Soft geometric decorative circles (matching inspiration card depth)
                  Positioned(
                    right: -46,
                    top: -42,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: LexoraColors.navyGlow.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 22,
                    bottom: -44,
                    child: Container(
                      width: 102,
                      height: 102,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: LexoraColors.goldBright,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: LexoraColors.goldBright,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'AI Case Prep',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: LexoraColors.obsidian,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          primaryCase != null
                              ? primaryCase.nextActionTitle
                              : 'Organize it before\nyou see a lawyer.',
                          style: GoogleFonts.manrope(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LexoraColors.obsidian,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(148, 46),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(primaryCase != null ? 'Open case' : 'New case'),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                                color: LexoraColors.goldBright,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 2-Column Bento Stat Cards (Clean White + Champagne Gold)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: LexoraColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: LexoraColors.obsidian.withValues(alpha: 0.035),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${cases.length}',
                          style: GoogleFonts.manrope(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.obsidian,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'cases saved',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: LexoraColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: LexoraColors.goldBright,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: LexoraColors.gold.withValues(alpha: 0.22),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$totalDocs',
                          style: GoogleFonts.manrope(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.obsidian,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'docs uploaded',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: LexoraColors.obsidian.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Clean horizontal quick action row inspired by screenshot 1 ("Lawyer review")
            LexoraSurfaceBox(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF1F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.gavel_rounded, color: LexoraColors.navy, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lawyer review',
                          style: GoogleFonts.manrope(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.obsidian,
                          ),
                        ),
                        Text(
                          'Share selected files with consent',
                          style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: LexoraColors.navy, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Recent cases',
                  style: GoogleFonts.manrope(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.obsidian,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenCases,
                  child: Text(
                    'See all',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.navyLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (casesProv.loading && cases.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator(color: LexoraColors.navy)),
              )
            else if (cases.isEmpty)
              LexoraSurfaceBox(
                padding: const EdgeInsets.all(22),
                child: Center(
                  child: Column(
                    children: [
                      const LexoraLogoMark(size: 40),
                      const SizedBox(height: 10),
                      Text(
                        'No cases yet',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.obsidian,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap the gold + button below to start organizing your first case.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...cases.take(3).map(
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
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: LexoraColors.obsidian,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: LexoraColors.textMuted),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${c.categoryLabel} · ${c.statusLabel} · ${c.documentCount} doc(s)',
                              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: (c.progressPercent / 100).clamp(0.0, 1.0),
                                minHeight: 6,
                                backgroundColor: LexoraColors.border,
                                valueColor: const AlwaysStoppedAnimation(LexoraColors.navy),
                              ),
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
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
          children: [
            Text(
              'My Cases',
              style: GoogleFonts.manrope(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: LexoraColors.obsidian,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 14),
            if (cases.isEmpty)
              LexoraSurfaceBox(
                padding: const EdgeInsets.all(22),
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
                      'Tap the center gold + button to create your first dispute file.',
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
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
