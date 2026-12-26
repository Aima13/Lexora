import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';

/// Clean Black & Sovereign Gold Welcome screen:
/// Subtle gold law motifs over obsidian black, bare Concept 2 gold law logo
/// (no outer circle), editorial serif headline, "Get Started", and "Already have an account? Sign in".
class SplashScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;
  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  const SplashScreen({
    super.key,
    required this.onAuthenticated,
    required this.onGetStarted,
    required this.onSignIn,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final auth = context.read<AuthProvider>();
    await auth.initialize();
    if (!mounted) return;
    if (auth.isAuthenticated) {
      widget.onAuthenticated();
      return;
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: LawWatermarkBackground(
        iconColor: LexoraColors.gold,
        opacity: 0.06,
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.25),
              radius: 0.85,
              colors: [
                LexoraColors.gold.withValues(alpha: 0.12),
                LexoraColors.canvas.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 32),
              child: Column(
                children: [
                  Row(
                    children: [
                      const LexoraLogoMark(size: 30),
                      const SizedBox(width: 10),
                      Text(
                        'LEXORA',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: LexoraColors.goldBright,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const LexoraLogoMark(size: 112),
                  const SizedBox(height: 28),
                  Text(
                    'Your Legal\nCompanion',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: LexoraColors.obsidian,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your case. Organized.\nYour next step. Clear.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      color: LexoraColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                  const Spacer(),
                  if (_checking)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: LexoraColors.gold,
                        ),
                      ),
                    )
                  else ...[
                    ElevatedButton(
                      onPressed: widget.onGetStarted,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Get Started'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: widget.onSignIn,
                      child: const Text('Already have an account? Sign in'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
