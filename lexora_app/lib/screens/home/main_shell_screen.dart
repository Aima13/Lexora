import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../models/lexora_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';
import '../cases/case_workspace_screen.dart';
import '../cases/new_case_screen.dart';
import '../documents/global_documents_screen.dart';
import '../lawyers/nearby_lawyers_screen.dart';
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

  void _openNewCase([String category = 'rental']) {
    final prov = context.read<CaseProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewCaseScreen(initialCategory: category)),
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
      _MyCasesTab(onNewCase: () => _openNewCase()),
      const GlobalDocumentsScreen(),
      ProfileScreen(onSignedOut: widget.onSignedOut),
    ];

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: LawWatermarkBackground(
        iconColor: LexoraColors.gold,
        opacity: 0.045,
        child: pages[_index],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              backgroundColor: LexoraColors.gold,
              foregroundColor: LexoraColors.onGold,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              onPressed: _openAskAi,
              icon: const Icon(Icons.auto_awesome, color: LexoraColors.onGold, size: 18),
              label: Text(
                'Ask AI',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            )
          : null,
      // Seamless Edge-to-Edge Dark Navigation Bar with Sovereign Gold active indicator
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: LexoraColors.deepBlack,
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Tooltip(
                    message: 'New case',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => _openNewCase(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: LexoraColors.gold,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: LexoraColors.gold.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: LexoraColors.onGold,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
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
    final fg = selected ? LexoraColors.goldBright : LexoraColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2.5,
              width: selected ? 30 : 0,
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
  final void Function(String category) onNewCase;
  final VoidCallback onAskAi;
  final VoidCallback onSignedOut;

  const _HomeTab({
    required this.onOpenCases,
    required this.onNewCase,
    required this.onAskAi,
    required this.onSignedOut,
  });

  static const _practiceAreas = [
    ('rental', 'Rental', Icons.home_work_outlined),
    ('payment', 'Payment', Icons.payments_outlined),
    ('employment', 'Employ.', Icons.badge_outlined),
    ('contract', 'Contract', Icons.handshake_outlined),
    ('other', 'Other', Icons.more_horiz_rounded),
  ];

  void _openQuickAccountSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LexoraColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                    backgroundColor: LexoraColors.gold,
                    child: Text(
                      (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        color: LexoraColors.onGold,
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
                    color: LexoraColors.goldBright,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                dense: true,
                leading: const Icon(Icons.edit_outlined),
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
                leading: const Icon(Icons.language),
                title: const Text('Language mode'),
                subtitle: Text(user?.languageDisplay ?? 'English'),
                onTap: () {
                  Navigator.pop(ctx);
                  showLanguageModeSheet(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.credit_card_outlined),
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

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.gold,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
          children: [
            // Top bar: Brand serif headline on left, Bell + Gold-ringed Avatar on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu
                            ? 'بکھرے ثبوتوں کو\nمضبوط کیس بنائیں'
                            : 'Turn scattered proof\ninto a strong case.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: LexoraColors.obsidian,
                          height: 1.18,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: LexoraColors.goldSoft,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: LexoraColors.gold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          user?.planDisplay ?? 'Free plan for 10 days',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: LexoraColors.goldBright,
                          ),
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
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: LexoraColors.goldBright,
                          ),
                        ),
                        if (casesProv.unreadNotificationCount > 0)
                          Positioned(
                            right: 11,
                            top: 11,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: LexoraColors.goldBright,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 2),
                    InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _openQuickAccountSheet(context),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: LexoraColors.gold, width: 1.6),
                        ),
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: LexoraColors.cardDark,
                          child: Text(
                            (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              color: LexoraColors.goldBright,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (casesProv.error != null) ...[
              LexoraFeedbackBanner.error(casesProv.error!),
              const SizedBox(height: 12),
            ],
            // Luxury Black & Gold Hero Case Card
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A2230), Color(0xFF111722)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.4)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -14,
                    bottom: -18,
                    child: Icon(
                      Icons.account_balance_outlined,
                      size: 138,
                      color: LexoraColors.gold.withValues(alpha: 0.11),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          primaryCase != null
                              ? primaryCase.nextActionTitle
                              : 'Reliable Legal\nCase Prep. Always.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: LexoraColors.obsidian,
                            height: 1.18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.62,
                          child: Text(
                            primaryCase != null
                                ? primaryCase.nextActionDescription
                                : 'Organize evidence, reconstruct timelines, and generate lawyer-ready PDF briefs.',
                            style: GoogleFonts.inter(
                              fontSize: 12.2,
                              color: LexoraColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: LexoraColors.gold,
                              foregroundColor: LexoraColors.onGold,
                              minimumSize: const Size(150, 40),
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
                                onNewCase('rental');
                              }
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(primaryCase != null ? 'Open case file' : 'Start a case'),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded, size: 16),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Case Categories Icon Row
            Row(
              children: [
                Text(
                  'Case Categories',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LexoraColors.obsidian,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenCases,
                  child: Text(
                    'View All',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.goldBright,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _practiceAreas.map((area) {
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onNewCase(area.$1),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: LexoraColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: LexoraColors.gold.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(area.$3, color: LexoraColors.goldBright, size: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        area.$2,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: LexoraColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            // Lawyer review compact row
            LexoraSurfaceBox(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LexoraColors.goldSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.gavel_rounded, color: LexoraColors.goldBright, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Request lawyer review',
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: LexoraColors.obsidian,
                          ),
                        ),
                        Text(
                          'Share selected files with explicit consent',
                          style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: LexoraColors.goldBright),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Nearby lawyers map row (Option 1 — OpenStreetMap + GPS)
            LexoraSurfaceBox(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NearbyLawyersScreen()),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LexoraColors.goldSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.map_outlined, color: LexoraColors.goldBright, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nearby lawyers & courts',
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: LexoraColors.obsidian,
                          ),
                        ),
                        Text(
                          'Locate public law offices around your area',
                          style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: LexoraColors.goldBright),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(
                  'Recent Cases',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LexoraColors.obsidian,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenCases,
                  child: Text(
                    'See all',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.goldBright,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (casesProv.loading && cases.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator(color: LexoraColors.gold)),
              )
            else if (cases.isEmpty)
              LexoraSurfaceBox(
                radius: 14,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const LexoraLogoMark(size: 38),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No cases yet',
                            style: GoogleFonts.manrope(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: LexoraColors.obsidian,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pick a case category above to begin preparing your first legal file.',
                            style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...cases.take(3).map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LexoraSurfaceBox(
                        radius: 14,
                        padding: const EdgeInsets.all(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CaseWorkspaceScreen(caseId: c.id)),
                          ).then((_) => casesProv.loadDashboard());
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title,
                                    style: GoogleFonts.manrope(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: LexoraColors.obsidian,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${c.categoryLabel} · ${c.documentCount} doc(s)',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: LexoraColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: LexoraColors.goldSoft,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: LexoraColors.gold.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                c.statusLabel,
                                style: GoogleFonts.inter(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: LexoraColors.goldBright,
                                ),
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

class _MyCasesTab extends StatefulWidget {
  final VoidCallback onNewCase;
  const _MyCasesTab({required this.onNewCase});

  @override
  State<_MyCasesTab> createState() => _MyCasesTabState();
}

class _MyCasesTabState extends State<_MyCasesTab> {
  final _searchCtrl = TextEditingController();
  String _selectedCat = 'all';

  static const _filters = [
    ('all', 'All'),
    ('rental', 'Rental'),
    ('payment', 'Payment'),
    ('employment', 'Employment'),
    ('contract', 'Contract'),
    ('other', 'Other'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<LexoraCase> _filtered(List<LexoraCase> cases) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return cases.where((c) {
      final catOk = _selectedCat == 'all' || c.category == _selectedCat;
      final qOk = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          c.categoryLabel.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final casesProv = context.watch<CaseProvider>();
    final cases = _filtered(casesProv.cases);

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.gold,
        onRefresh: () => casesProv.loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                Text(
                  'My Cases',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: LexoraColors.obsidian,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: widget.onNewCase,
                  icon: const Icon(Icons.add, size: 18, color: LexoraColors.goldBright),
                  label: Text(
                    'New case',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      color: LexoraColors.goldBright,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Search Bar (inspired by image 3)
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search cases by title or keyword...',
                prefixIcon: const Icon(Icons.search_rounded, color: LexoraColors.goldBright),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            // Filter Chips ("All", "Rental", "Payment", ...)
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final f = _filters[i];
                  final active = _selectedCat == f.$1;
                  return ChoiceChip(
                    label: Text(f.$2),
                    selected: active,
                    selectedColor: LexoraColors.gold,
                    backgroundColor: LexoraColors.surface,
                    side: BorderSide(
                      color: active ? LexoraColors.gold : LexoraColors.border,
                    ),
                    labelStyle: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? LexoraColors.onGold : LexoraColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _selectedCat = f.$1),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            if (cases.isEmpty)
              LexoraSurfaceBox(
                radius: 14,
                padding: const EdgeInsets.all(20),
                child: Text(
                  casesProv.cases.isEmpty
                      ? 'No cases yet. Tap "New case" to start preparing your dispute file.'
                      : 'No cases match your search or selected filter.',
                  style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                ),
              )
            else
              ...cases.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: LexoraSurfaceBox(
                    radius: 14,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CaseWorkspaceScreen(caseId: c.id)),
                      ).then((_) => casesProv.loadDashboard());
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: LexoraColors.goldSoft,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: LexoraColors.gold.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              c.title.isNotEmpty ? c.title[0].toUpperCase() : 'C',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: LexoraColors.goldBright,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.title,
                                      style: GoogleFonts.manrope(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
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
                                '${c.categoryLabel} · ${c.currency} ${c.disputeAmount.toStringAsFixed(0)} · ${c.documentCount} doc(s)',
                                style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                              ),
                              const SizedBox(height: 6),
                              StatusDotLabel(
                                label: c.statusLabel,
                                color: c.status == 'report_generated'
                                    ? LexoraColors.success
                                    : c.status == 'needs_information'
                                        ? LexoraColors.warning
                                        : LexoraColors.goldBright,
                              ),
                            ],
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
