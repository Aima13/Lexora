import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_constants.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onSignedUp;
  const SignUpScreen({super.key, required this.onSignedUp});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _selectedCity;
  String _accountType = 'individual';
  String _role = 'user';
  bool _obscure = true;
  bool _acceptTerms = false;
  String? _termsError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _termsError = null);
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      setState(() => _termsError = 'Accept the Terms and Privacy Policy to continue.');
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
      city: _selectedCity ?? '',
      accountType: _accountType,
      role: _role,
      acceptTerms: _acceptTerms,
    );
    if (ok && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      widget.onSignedUp();
    }
  }

  Widget _requiredLabel(BuildContext context, String text) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: LexoraColors.obsidian,
            ),
        children: [
          TextSpan(text: text),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: LexoraColors.danger, fontWeight: FontWeight.w800),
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
      appBar: AppBar(title: const Text('Create Account')),
      body: LawWatermarkBackground(
        opacity: 0.04,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Start your case file',
                    style: GoogleFonts.manrope(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.obsidian,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Create a private account to organize your documents and timeline.',
                    style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '* Required field',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: LexoraColors.danger,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (auth.error != null) ...[
                    LexoraFeedbackBanner.error(auth.error!),
                    const SizedBox(height: 16),
                  ],
                  _requiredLabel(context, 'Full name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(hintText: 'Ayesha Khan'),
                    validator: (v) {
                      if (v == null || v.trim().length < 2) return 'Enter your full name.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _requiredLabel(context, 'Email'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: 'you@example.com'),
                    validator: (v) {
                      if (v == null || !v.contains('@') || !v.contains('.')) {
                        return 'Enter a complete email address.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _requiredLabel(context, 'Password'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      hintText: 'At least 8 characters',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: LexoraColors.textMuted,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 8) return 'Use at least 8 characters.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _requiredLabel(context, 'Confirm password'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _confirmCtrl,
                    obscureText: _obscure,
                    decoration: const InputDecoration(hintText: 'Re-enter password'),
                    validator: (v) {
                      if (v != _passCtrl.text) return 'Passwords don’t match.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _requiredLabel(context, 'I am signing up as'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Client / User')),
                          selected: _role == 'user',
                          selectedColor: LexoraColors.gold,
                          backgroundColor: LexoraColors.surface,
                          side: BorderSide(
                            color: _role == 'user' ? LexoraColors.gold : LexoraColors.border,
                          ),
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            color: _role == 'user' ? LexoraColors.onGold : LexoraColors.textPrimary,
                          ),
                          onSelected: (_) => setState(() => _role = 'user'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Lawyer (Demo)')),
                          selected: _role == 'lawyer',
                          selectedColor: LexoraColors.gold,
                          backgroundColor: LexoraColors.surface,
                          side: BorderSide(
                            color: _role == 'lawyer' ? LexoraColors.gold : LexoraColors.border,
                          ),
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            color: _role == 'lawyer' ? LexoraColors.onGold : LexoraColors.textPrimary,
                          ),
                          onSelected: (_) => setState(() => _role = 'lawyer'),
                        ),
                      ),
                    ],
                  ),
                  if (_role == 'lawyer') ...[
                    const SizedBox(height: 6),
                    Text(
                      'Demo Lawyer Portal — real bar license verification is pending for production.',
                      style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.goldBright),
                    ),
                  ],
                  if (_role == 'user') ...[
                    const SizedBox(height: 14),
                    _requiredLabel(context, 'Account / Business type'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Individual')),
                            selected: _accountType == 'individual',
                            selectedColor: LexoraColors.gold,
                            backgroundColor: LexoraColors.surface,
                            side: BorderSide(
                              color: _accountType == 'individual'
                                  ? LexoraColors.gold
                                  : LexoraColors.border,
                            ),
                            labelStyle: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              color: _accountType == 'individual'
                                  ? LexoraColors.onGold
                                  : LexoraColors.textPrimary,
                            ),
                            onSelected: (_) => setState(() => _accountType = 'individual'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Small business')),
                            selected: _accountType == 'small_business',
                            selectedColor: LexoraColors.gold,
                            backgroundColor: LexoraColors.surface,
                            side: BorderSide(
                              color: _accountType == 'small_business'
                                  ? LexoraColors.gold
                                  : LexoraColors.border,
                            ),
                            labelStyle: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              color: _accountType == 'small_business'
                                  ? LexoraColors.onGold
                                  : LexoraColors.textPrimary,
                            ),
                            onSelected: (_) => setState(() => _accountType = 'small_business'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  _requiredLabel(context, 'City'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCity,
                    dropdownColor: LexoraColors.surface,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_city_outlined, color: LexoraColors.goldBright),
                      hintText: 'Select your city',
                    ),
                    items: kPakistanCities
                        .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCity = v),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Select your city.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: _acceptTerms,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: LexoraColors.gold,
                    title: RichText(
                      text: TextSpan(
                        style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textPrimary),
                        children: const [
                          TextSpan(text: 'I accept the Terms and Privacy Policy'),
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: LexoraColors.danger, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                  ),
                  if (_termsError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        _termsError!,
                        style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.danger),
                      ),
                    ),
                  const SizedBox(height: 10),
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
                        : const Text('Create Account'),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Already have an account? Sign in',
                        style: GoogleFonts.inter(
                          color: LexoraColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
