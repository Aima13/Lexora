import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onReady;
  const SplashScreen({super.key, required this.onReady});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await context.read<AuthProvider>().initialize();
    await Future.delayed(const Duration(milliseconds: 650));
    if (mounted) widget.onReady();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            children: [
              const Spacer(),
              const LexoraLogoMark(size: 108),
              const SizedBox(height: 22),
              Text(
                'LEXORA',
                style: GoogleFonts.manrope(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: LexoraColors.navy,
                  letterSpacing: 7,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your case. Organized.\nYour next step. Clear.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: LexoraColors.textMuted,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: LexoraColors.navy,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Legal case preparation platform',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: LexoraColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
