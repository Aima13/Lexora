import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const OnboardingScreen({super.key, required this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    await context.read<AuthProvider>().completeOnboarding();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const LexoraLogoMark(size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Lexora',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.navy,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _complete,
                    child: Text(
                      'Skip',
                      style: GoogleFonts.inter(
                        color: LexoraColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _Slide(
                      title: 'Make sense of your legal situation.',
                      body: 'Explain what happened in your own words. Lexora asks clear follow-up questions to capture key facts.',
                      illustration: _OnboardingVisual(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: LexoraColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: LexoraColors.border),
                            ),
                            child: Text(
                              '“My landlord kept my security deposit after I moved out.”',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: LexoraColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _MetaPill('Who'),
                              _MetaPill('When'),
                              _MetaPill('How much'),
                              _MetaPill('Outcome'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _Slide(
                      title: 'Bring your documents together. Let Lexora organize the facts.',
                      body: 'Agreements, payment receipts, and WhatsApp screenshots extracted and indexed in one secure case file.',
                      illustration: const _OnboardingVisual(
                        children: [
                          _DocPreviewRow(
                            icon: Icons.description_outlined,
                            title: 'Rental Agreement',
                            subtitle: 'PDF · Key clauses extracted',
                          ),
                          Divider(height: 20),
                          _DocPreviewRow(
                            icon: Icons.receipt_long_outlined,
                            title: 'Payment Receipt',
                            subtitle: 'Image · Amount and date',
                          ),
                          Divider(height: 20),
                          _DocPreviewRow(
                            icon: Icons.chat_bubble_outline,
                            title: 'WhatsApp Conversation',
                            subtitle: 'Screenshot · Messages & timestamps',
                          ),
                        ],
                      ),
                    ),
                    _Slide(
                      title: 'Prepare a clear case file before meeting a lawyer.',
                      body: 'Get a chronological timeline, evidence index, flagged gaps, and questions to ask a qualified advocate.',
                      illustration: const _OnboardingVisual(
                        children: [
                          _DocPreviewRow(
                            icon: Icons.article_outlined,
                            title: 'Case summary',
                            subtitle: 'User statements separated from documents',
                          ),
                          Divider(height: 20),
                          _DocPreviewRow(
                            icon: Icons.timeline,
                            title: 'Chronological timeline',
                            subtitle: 'Source references on every event',
                          ),
                          Divider(height: 20),
                          _DocPreviewRow(
                            icon: Icons.verified_outlined,
                            title: 'Evidence index & PDF report',
                            subtitle: 'Ready to preview, download, or share',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final active = i == _page;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? LexoraColors.navy : LexoraColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_page < 2) {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  } else {
                    _complete();
                  }
                },
                child: Text(_page < 2 ? 'Next' : 'Get Started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  final String title;
  final String body;
  final Widget illustration;

  const _Slide({
    required this.title,
    required this.body,
    required this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        illustration,
        const SizedBox(height: 32),
        Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: LexoraColors.navy,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          body,
          style: GoogleFonts.inter(
            fontSize: 14.5,
            color: LexoraColors.textMuted,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _OnboardingVisual extends StatelessWidget {
  final List<Widget> children;
  const _OnboardingVisual({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LexoraColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LexoraColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  const _MetaPill(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: LexoraColors.goldSoft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: LexoraColors.navy,
        ),
      ),
    );
  }
}

class _DocPreviewRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _DocPreviewRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: LexoraColors.canvas,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: LexoraColors.border),
          ),
          child: Icon(icon, size: 19, color: LexoraColors.navy),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: LexoraColors.navy,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: LexoraColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
