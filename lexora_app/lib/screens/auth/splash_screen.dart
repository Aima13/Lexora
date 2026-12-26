import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/law_watermark_background.dart';
import '../../widgets/lexora_components.dart';

/// First screen of Lexora:
/// Restores an active session silently; otherwise stays on a refined Welcome screen
/// featuring the Concept 2 law logo, subtle mini law motifs in the background,
/// "Get Started", and "Already have an account? Sign in".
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
        iconColor: LexoraColors.navy,
        opacity: 0.06,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 20, 26, 28),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: LexoraColors.goldSoft,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      'LegalTech · Pakistan',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: LexoraColors.navy,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // Soft concentric halo behind the law logo
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: LexoraColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: LexoraColors.obsidian.withValues(alpha: 0.06),
                        blurRadius: 32,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: const LexoraLogoMark(size: 108),
                ),
                const SizedBox(height: 26),
                Text(
                  'LEXORA',
                  style: GoogleFonts.manrope(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: LexoraColors.obsidian,
                    letterSpacing: 8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your case. Organized.\nYour next step. Clear.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: LexoraColors.textMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _HeroMiniTag(Icons.auto_awesome, 'Agentic AI'),
                    _HeroMiniTag(Icons.document_scanner_outlined, 'OCR Intel'),
                    _HeroMiniTag(Icons.mic_none, 'Voice Ask AI'),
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
                        strokeWidth: 2.5,
                        color: LexoraColors.navy,
                      ),
                    ),
                  )
                else ...[
                  ElevatedButton(
                    onPressed: widget.onGetStarted,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Get Started'),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: LexoraColors.goldBright,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward,
                            size: 14,
                            color: LexoraColors.obsidian,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: widget.onSignIn,
                    child: const Text('Already have an account? Sign in'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Case preparation & legal information — not legal advice.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      color: LexoraColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroMiniTag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroMiniTag(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: LexoraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LexoraColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: LexoraColors.gold),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: LexoraColors.obsidian,
            ),
          ),
        ],
      ),
    );
  }
}
