import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';

/// Bespoke Black & Sovereign Gold Welcome screen:
/// Subtle gold law motifs over obsidian black, golden halo around the Concept 2 law mark,
/// editorial serif headline ("Your Legal Companion"), burnished gold "Get Started",
/// and gold-bordered "Already have an account? Sign in".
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
                LexoraColors.gold.withValues(alpha: 0.14),
                LexoraColors.canvas.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 30),
              child: Column(
                children: [
                  Row(
                    children: [
                      const LexoraLogoMark(size: 30),
                      const SizedBox(width: 10),
                      Text(
                        'LEXORA',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: LexoraColors.goldBright,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: LexoraColors.goldSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: LexoraColors.gold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          'Pakistan',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: LexoraColors.goldBright,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: LexoraColors.cardDark,
                      border: Border.all(
                        color: LexoraColors.gold.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: LexoraColors.gold.withValues(alpha: 0.18),
                          blurRadius: 42,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const LexoraLogoMark(size: 104),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Your Legal\nCompanion',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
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
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _GoldChip(Icons.auto_awesome, 'Agentic AI'),
                      _GoldChip(Icons.document_scanner_outlined, 'OCR Intel'),
                      _GoldChip(Icons.mic_none, 'Voice Ask AI'),
                    ],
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
                    const SizedBox(height: 14),
                    Text(
                      'Case preparation & legal information — not legal advice.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 11.2,
                        color: LexoraColors.textMuted,
                      ),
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

class _GoldChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _GoldChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: LexoraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: LexoraColors.goldBright),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: LexoraColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
