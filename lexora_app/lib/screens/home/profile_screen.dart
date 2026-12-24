import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_config.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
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
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
                color: LexoraColors.navy,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: current == 'English' ? LexoraColors.navy : LexoraColors.border,
                ),
              ),
              leading: const Icon(Icons.language, color: LexoraColors.navy),
              title: Text(
                'English',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: LexoraColors.navy),
              ),
              subtitle: const Text('Default interface language'),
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
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: current == 'Urdu' ? LexoraColors.navy : LexoraColors.border,
                ),
              ),
              leading: const Icon(Icons.translate, color: LexoraColors.gold),
              title: Text(
                'اردو (Urdu)',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: LexoraColors.navy),
              ),
              subtitle: const Text('اردو زبان میں خوش آمدید اور لیبلز'),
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

class ProfileScreen extends StatelessWidget {
  final VoidCallback onSignedOut;
  const ProfileScreen({super.key, required this.onSignedOut});

  Future<void> _editServerUrl(BuildContext context) async {
    final ctrl = TextEditingController(text: AppConfig.baseUrl);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend server URL'),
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final subtitleMeta = [
      if (user?.city.isNotEmpty == true) user!.city,
      if (user?.phone.isNotEmpty == true) user!.phone,
      if (user?.accountType == 'small_business') 'Small business' else 'Individual',
    ].join(' · ');

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        children: [
          Text(
            user?.isUrdu == true ? 'پروفائل' : 'Profile',
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: LexoraColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          LexoraSurfaceBox(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: LexoraColors.navy,
                  child: Text(
                    (user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'L').toUpperCase(),
                    style: GoogleFonts.manrope(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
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
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: LexoraColors.navy,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                      ),
                      if (subtitleMeta.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitleMeta,
                          style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.navyLight),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LexoraSurfaceBox(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.person_outline,
                  title: user?.isUrdu == true ? 'پروفائل میں ترمیم کریں' : 'Edit profile',
                  subtitle: user?.isUrdu == true
                      ? 'نام، فون، شہر، اکاؤنٹ قسم اور زبان'
                      : 'Name, phone, city, account type & language',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                    );
                  },
                ),
                const Divider(),
                _ProfileRow(
                  icon: Icons.language,
                  title: user?.isUrdu == true ? 'زبان منتخب کریں' : 'Language mode',
                  subtitle: user?.languageDisplay ?? 'English',
                  onTap: () => showLanguageModeSheet(context),
                ),
                const Divider(),
                SwitchListTile(
                  value: user?.notificationsEnabled ?? true,
                  activeThumbColor: LexoraColors.navy,
                  secondary: const Icon(Icons.notifications_none, color: LexoraColors.navy),
                  title: Text(
                    user?.isUrdu == true ? 'اطلاعات' : 'Notifications',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: LexoraColors.navy,
                    ),
                  ),
                  subtitle: Text(
                    (user?.notificationsEnabled ?? true) ? 'Case reminders on' : 'Case reminders off',
                    style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                  ),
                  onChanged: (v) => auth.updateProfile(notificationsEnabled: v),
                ),
                const Divider(),
                _ProfileRow(
                  icon: Icons.workspace_premium_outlined,
                  title: user?.isUrdu == true ? 'سبسکرپشن' : 'Subscription',
                  subtitle: user?.planDisplay ?? 'Free plan for 10 days',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PricingScreen()),
                    );
                  },
                ),
                const Divider(),
                _ProfileRow(
                  icon: Icons.dns_outlined,
                  title: 'Backend server',
                  subtitle: AppConfig.baseUrl,
                  onTap: () => _editServerUrl(context),
                ),
                const Divider(),
                _ProfileRow(
                  icon: Icons.delete_outline,
                  title: user?.isUrdu == true ? 'اکاؤنٹ حذف کریں' : 'Delete account',
                  subtitle: 'Asks for confirmation',
                  textColor: LexoraColors.danger,
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete account?'),
                        content: const Text(
                          'This permanently removes your account, cases, documents, and reports from the database.',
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
                        onSignedOut();
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                context.read<CaseProvider>().clear();
                onSignedOut();
              }
            },
            icon: const Icon(Icons.logout, size: 18),
            label: Text(user?.isUrdu == true ? 'لاگ آؤٹ' : 'Log out'),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? textColor;

  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? LexoraColors.navy),
      title: Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: textColor ?? LexoraColors.navy,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18, color: LexoraColors.textMuted),
      onTap: onTap,
    );
  }
}
