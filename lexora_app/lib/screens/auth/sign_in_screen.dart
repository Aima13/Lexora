import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_config.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';
import 'forgot_password_screen.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  final VoidCallback onSignedIn;
  const SignInScreen({super.key, required this.onSignedIn});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('lexora_saved_email');
    if (saved != null && mounted) _emailCtrl.text = saved;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (ok) {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString('lexora_saved_email', _emailCtrl.text.trim());
      } else {
        await prefs.remove('lexora_saved_email');
      }
      widget.onSignedIn();
    }
  }

  Future<void> _openServerSettings() async {
    final ctrl = TextEditingController(text: AppConfig.baseUrl);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LexoraColors.surface,
        title: Text(
          'Backend server URL',
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w800,
            color: LexoraColors.navy,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your deployed HTTPS backend API URL (e.g. https://lexora-api.onrender.com/api).',
              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'API Base URL',
                hintText: 'https://your-backend.com/api',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await AppConfig.setBaseUrl(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Server set to ${AppConfig.baseUrl}')),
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
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LexoraBrandHeader(
                  markSize: 34,
                  fontSize: 20,
                  trailing: IconButton(
                    tooltip: 'Server settings',
                    onPressed: _openServerSettings,
                    icon: const Icon(Icons.dns_outlined, color: LexoraColors.textMuted),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Welcome back',
                  style: GoogleFonts.manrope(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sign in to continue preparing your case file.',
                  style: GoogleFonts.inter(fontSize: 14, color: LexoraColors.textMuted),
                ),
                const SizedBox(height: 24),
                if (auth.error != null) ...[
                  LexoraFeedbackBanner.error(auth.error!),
                  const SizedBox(height: 16),
                ],
                Text('Email', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(hintText: 'you@example.com'),
                  validator: (v) {
                    if (v == null || !v.contains('@') || !v.contains('.')) {
                      return 'Enter a complete email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text('Password', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: LexoraColors.textMuted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter your password.';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      activeColor: LexoraColors.navy,
                      onChanged: (v) => setState(() => _rememberMe = v ?? true),
                    ),
                    Text(
                      'Remember me',
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textPrimary),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                        );
                      },
                      child: Text(
                        'Forgot password?',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: LexoraColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: auth.loading ? null : _submit,
                  child: auth.loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: LexoraColors.onGold,
                          ),
                        )
                      : const Text('Sign In'),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () {
                    auth.clearError();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SignUpScreen(onSignedUp: widget.onSignedIn),
                      ),
                    );
                  },
                  child: const Text('Create Account'),
                ),
                const SizedBox(height: 20),
                Text(
                  'Note: Lexora provides case preparation and legal information only, not legal advice.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'API: ${AppConfig.baseUrl}',
                    style: GoogleFonts.inter(fontSize: 11, color: LexoraColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
