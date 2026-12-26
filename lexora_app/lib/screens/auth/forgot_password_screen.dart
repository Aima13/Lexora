import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      setState(() {
        _isError = true;
        _message = 'Enter a complete email address.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final msg = await context.read<AuthProvider>().forgotPassword(email);
      setState(() {
        _isError = false;
        _message = msg;
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _message = e.toString();
      });
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Forgot your password?',
                style: GoogleFonts.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: LexoraColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the email linked to your account. If SMTP email delivery is configured on the server, reset instructions will be sent.',
                style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                ),
              ),
              const SizedBox(height: 16),
              if (_message != null) ...[
                _isError
                    ? LexoraFeedbackBanner.warning(_message!)
                    : LexoraFeedbackBanner.success(_message!),
                const SizedBox(height: 16),
              ],
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LexoraColors.onGold,
                        ),
                      )
                    : const Text('Request Reset Link'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
