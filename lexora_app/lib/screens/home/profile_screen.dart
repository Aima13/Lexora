import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_config.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import '../admin/admin_dashboard_screen.dart';
import '../monetization/pricing_screen.dart';
import 'edit_profile_screen.dart';

/// Shared Language Mode selector dialog (English + Urdu) used from both Home and Profile.
Future<void> showLanguageModeSheet(BuildContext context) async {
  final auth = context.read<AuthProvider>();
  final current = auth.user?.language == 'Urdu' ? 'Urdu' : 'English';

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: LexoraColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Language mode / زبان منتخب کریں',
              style: GoogleFonts.manrope(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: LexoraColors.obsidian,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: current == 'English' ? LexoraColors.navy : LexoraColors.border,
                ),
              ),
              leading: const Icon(Icons.language, color: LexoraColors.navy),
              title: Text(
                'English',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: LexoraColors.obsidian),
              ),
              trailing: current == 'English'
                  ? const Icon(Icons.check_circle, color: LexoraColors.success)
                  : null,
              onTap: () async {
                Navigator.pop(ctx);
                await auth.updateProfile(language: 'English');
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: current == 'Urdu' ? LexoraColors.navy : LexoraColors.border,
                ),
              ),
              leading: const Icon(Icons.translate, color: LexoraColors.gold),
              title: Text(
                'اردو (Urdu)',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: LexoraColors.obsidian),
              ),
              trailing: current == 'Urdu'
                  ? const Icon(Icons.check_circle, color: LexoraColors.success)
                  : null,
              onTap: () async {
                Navigator.pop(ctx);
                await auth.updateProfile(language: 'Urdu');
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// Profile & Settings screen inspired by screenshot 2:
/// Dark Obsidian Navy profile hero card, rounded white toggle card, server URL card,
/// pill Log out button, and a **7-tap secret Admin Mode unlock** on the final build footer card.
class ProfileScreen extends StatefulWidget {
  final VoidCallback onSignedOut;
  const ProfileScreen({super.key, required this.onSignedOut});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _adminTapCount = 0;

  Future<void> _editCity(BuildContext context, String current) async {
    final auth = context.read<AuthProvider>();
    final ctrl = TextEditingController(text: current);
    const quickCities = ['Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Peshawar'];
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('City'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Your city',
                  hintText: 'e.g. Lahore, Karachi, Islamabad',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: quickCities
                    .map(
                      (c) => ActionChip(
                        label: Text(c, style: GoogleFonts.inter(fontSize: 12)),
                        onPressed: () => setDlg(() => ctrl.text = c),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final v = ctrl.text.trim();
                Navigator.pop(ctx);
                if (v.isNotEmpty) {
                  await auth.updateProfile(city: v);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editAccountType(BuildContext context, String current) async {
    final auth = context.read<AuthProvider>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: LexoraColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account / Business type',
                style: GoogleFonts.manrope(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: LexoraColors.obsidian,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: current == 'individual' ? LexoraColors.navy : LexoraColors.border,
                  ),
                ),
                leading: const Icon(Icons.person_outline, color: LexoraColors.navy),
                title: const Text('Individual'),
                subtitle: const Text('Personal disputes (rental, salary, payments)'),
                trailing: current == 'individual'
                    ? const Icon(Icons.check_circle, color: LexoraColors.success)
                    : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  await auth.updateProfile(accountType: 'individual');
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: current == 'small_business' ? LexoraColors.navy : LexoraColors.border,
                  ),
                ),
                leading: const Icon(Icons.business_center_outlined, color: LexoraColors.gold),
                title: const Text('Small business'),
                subtitle: const Text('Invoices, vendor contracts & client disputes'),
                trailing: current == 'small_business'
                    ? const Icon(Icons.check_circle, color: LexoraColors.success)
                    : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  await auth.updateProfile(accountType: 'small_business');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editServerUrl(BuildContext context) async {
    final ctrl = TextEditingController(text: AppConfig.baseUrl);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(labelText: 'API Base URL'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await AppConfig.setBaseUrl(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Updated API URL: ${AppConfig.baseUrl}')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleVersionTap() async {
    final auth = context.read<AuthProvider>();
    if (auth.user?.role == 'admin') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
      );
      return;
    }

    _adminTapCount++;
    final remaining = 7 - _adminTapCount;

    if (remaining > 0) {
      if (_adminTapCount >= 3) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 1),
              content: Text('Tap $remaining more time${remaining == 1 ? "" : "s"} to unlock Admin Mode'),
            ),
          );
      }
      return;
    }

    // Reached 7 taps -> reset counter and prompt for server-verified admin passcode
    _adminTapCount = 0;
    final codeCtrl = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Activate Admin Mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the server admin passcode to activate admin access for this account.',
              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: codeCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Admin Passcode',
                hintText: 'ADMIN_ACCESS_CODE',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Unlock')),
        ],
      ),
    );

    if (submitted == true && mounted) {
      final ok = await auth.unlockAdmin(codeCtrl.text.trim());
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin Mode activated!')),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.error ?? 'Could not activate Admin Mode.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isAdmin = user?.role == 'admin';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 115),
        children: [
          Text(
            user?.isUrdu == true ? 'پروفائل' : 'Profile',
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: LexoraColors.obsidian,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          // Obsidian Navy Profile Hero Card (inspired by screenshot 2)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: LexoraColors.cardDark,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.4)),
              boxShadow: [
                BoxShadow(
                  color: LexoraColors.obsidian.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: LexoraColors.goldBright,
                  child: Text(
                    (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                    style: GoogleFonts.manrope(
                      color: LexoraColors.obsidian,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'User',
                        style: GoogleFonts.manrope(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.obsidian,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.onNavyMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit profile',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, color: LexoraColors.goldBright),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Grouped Settings Card (white rounded 24px with switches & clean dividers)
          LexoraSurfaceBox(
            radius: 24,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  value: user?.notificationsEnabled ?? true,
                  title: Text(
                    user?.isUrdu == true ? 'اطلاعات' : 'Case alerts & reminders',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: LexoraColors.obsidian,
                    ),
                  ),
                  onChanged: (v) => auth.updateProfile(notificationsEnabled: v),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.location_city_outlined, color: LexoraColors.navy),
                  title: Text(
                    user?.isUrdu == true ? 'شہر' : 'City',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: LexoraColors.obsidian,
                    ),
                  ),
                  subtitle: Text(
                    user?.city.isNotEmpty == true ? user!.city : 'Not set — tap to choose',
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: LexoraColors.textMuted),
                  onTap: () => _editCity(context, user?.city ?? ''),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.business_center_outlined, color: LexoraColors.navy),
                  title: Text(
                    user?.isUrdu == true ? 'اکاؤنٹ / کاروبار کی قسم' : 'Account / Business type',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: LexoraColors.obsidian,
                    ),
                  ),
                  subtitle: Text(
                    user?.accountType == 'small_business' ? 'Small business' : 'Individual',
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: LexoraColors.textMuted),
                  onTap: () => _editAccountType(context, user?.accountType ?? 'individual'),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.language, color: LexoraColors.navy),
                  title: Text(
                    user?.isUrdu == true ? 'زبان منتخب کریں' : 'Language mode',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: LexoraColors.obsidian,
                    ),
                  ),
                  subtitle: Text(
                    user?.languageDisplay ?? 'English',
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: LexoraColors.textMuted),
                  onTap: () => showLanguageModeSheet(context),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined, color: LexoraColors.gold),
                  title: Text(
                    user?.isUrdu == true ? 'سبسکرپشن' : 'Subscription',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: LexoraColors.obsidian,
                    ),
                  ),
                  subtitle: Text(
                    user?.planDisplay ?? 'Free plan for 10 days',
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: LexoraColors.textMuted),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PricingScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Server URL card (matching screenshot 2)
          LexoraSurfaceBox(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () => _editServerUrl(context),
            child: Row(
              children: [
                const Icon(Icons.code_rounded, color: LexoraColors.navy),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Backend Server URL',
                        style: GoogleFonts.manrope(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.obsidian,
                        ),
                      ),
                      Text(
                        AppConfig.baseUrl,
                        style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: LexoraColors.textMuted),
              ],
            ),
          ),
          if (isAdmin) ...[
            const SizedBox(height: 14),
            LexoraSurfaceBox(
              radius: 22,
              color: LexoraColors.gold,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                );
              },
              child: Row(
                children: [
                  const Icon(Icons.admin_panel_settings_rounded, color: LexoraColors.onGold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Open Admin Console',
                          style: GoogleFonts.manrope(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.onGold,
                          ),
                        ),
                        Text(
                          'Users, cases, reviews & payment proofs',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: LexoraColors.onGold.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: LexoraColors.onGold),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          // Rounded dark pill Log out button (with gold border & icon)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: LexoraColors.cardDark,
              foregroundColor: LexoraColors.obsidian,
              side: BorderSide(color: LexoraColors.gold.withValues(alpha: 0.45)),
              minimumSize: const Size(double.infinity, 52),
            ),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                context.read<CaseProvider>().clear();
                widget.onSignedOut();
              }
            },
            icon: const Icon(Icons.logout_rounded, color: LexoraColors.goldBright, size: 19),
            label: Text(user?.isUrdu == true ? 'لاگ آؤٹ' : 'Log out'),
          ),
          const SizedBox(height: 12),
          // Delete account subtle row
          Center(
            child: TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete account?'),
                    content: const Text(
                      'This permanently removes your account, cases, documents, and reports.',
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: TextButton.styleFrom(foregroundColor: LexoraColors.danger),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  final ok = await auth.deleteAccount();
                  if (ok && context.mounted) {
                    context.read<CaseProvider>().clear();
                    widget.onSignedOut();
                  }
                }
              },
              child: Text(
                'Delete account',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: LexoraColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // LAST SECTION: Tap 7 times to activate Admin Mode
          LexoraSurfaceBox(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: _handleVersionTap,
            child: Row(
              children: [
                const LexoraLogoMark(size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lexora LegalTech',
                        style: GoogleFonts.manrope(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.obsidian,
                        ),
                      ),
                      Text(
                        isAdmin ? 'Version 1.0.0 · Admin Mode active' : 'Version 1.0.0 (Build 1)',
                        style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                      ),
                    ],
                  ),
                ),
                if (isAdmin)
                  const Icon(Icons.verified_user, color: LexoraColors.success, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
