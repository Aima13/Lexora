import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _cityCtrl;
  late String _language;
  late String _accountType;
  bool _saving = false;
  String? _error;

  static const _quickCities = [
    'Lahore',
    'Karachi',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Peshawar',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _cityCtrl = TextEditingController(text: user?.city ?? '');
    _language = user?.language == 'Urdu' ? 'Urdu' : 'English';
    _accountType = user?.accountType == 'small_business' ? 'small_business' : 'individual';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await context.read<AuthProvider>().updateProfile(
          fullName: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          accountType: _accountType,
          language: _language,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _language == 'Urdu' ? 'پروفائل محفوظ ہو گیا۔' : 'Profile updated successfully.',
          ),
        ),
      );
      Navigator.pop(context);
    } else {
      setState(() => _error = context.read<AuthProvider>().error ?? 'Could not save profile.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: LexoraColors.gold,
                      child: Text(
                        (_nameCtrl.text.isNotEmpty ? _nameCtrl.text[0] : 'L').toUpperCase(),
                        style: GoogleFonts.manrope(
                          color: LexoraColors.onGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.email ?? '',
                      style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                LexoraFeedbackBanner.error(_error!),
                const SizedBox(height: 14),
              ],
              Text('Full name *', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline, color: LexoraColors.navy),
                  hintText: 'Your full name',
                ),
                validator: (v) =>
                    v == null || v.trim().length < 2 ? 'Enter your full name.' : null,
              ),
              const SizedBox(height: 16),
              Text('Email (account ID)', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextFormField(
                initialValue: user?.email ?? '',
                enabled: false,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.email_outlined, color: LexoraColors.textMuted),
                ),
              ),
              const SizedBox(height: 16),
              Text('Phone number (optional)', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone_outlined, color: LexoraColors.navy),
                  hintText: '+92 300 1234567',
                ),
              ),
              const SizedBox(height: 16),
              Text('City (optional)', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.location_city_outlined, color: LexoraColors.navy),
                  hintText: 'e.g. Lahore, Karachi, Islamabad',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _quickCities
                    .map(
                      (c) => ActionChip(
                        backgroundColor: _cityCtrl.text == c
                            ? LexoraColors.goldSoft
                            : LexoraColors.surface,
                        label: Text(c, style: GoogleFonts.inter(fontSize: 12)),
                        side: const BorderSide(color: LexoraColors.border),
                        onPressed: () => setState(() => _cityCtrl.text = c),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              Text('Account type', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Individual')),
                      selected: _accountType == 'individual',
                      selectedColor: LexoraColors.navy,
                      backgroundColor: LexoraColors.surface,
                      labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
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
                      selectedColor: LexoraColors.navy,
                      backgroundColor: LexoraColors.surface,
                      labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: _accountType == 'small_business'
                            ? LexoraColors.onGold
                            : LexoraColors.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _accountType = 'small_business'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Language mode', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('English')),
                      selected: _language == 'English',
                      selectedColor: LexoraColors.navy,
                      backgroundColor: LexoraColors.surface,
                      labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: _language == 'English'
                            ? LexoraColors.onGold
                            : LexoraColors.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _language = 'English'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('اردو (Urdu)')),
                      selected: _language == 'Urdu',
                      selectedColor: LexoraColors.navy,
                      backgroundColor: LexoraColors.surface,
                      labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: _language == 'Urdu'
                            ? LexoraColors.onGold
                            : LexoraColors.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _language = 'Urdu'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LexoraColors.onGold,
                        ),
                      )
                    : const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
