import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/lexora_theme.dart';
import '../../widgets/lexora_components.dart';

/// Sandbox Receipt screen matching `23_Receipt.html`.
class ReceiptScreen extends StatelessWidget {
  final String planName;
  final int amountPkr;
  final String reference;

  const ReceiptScreen({
    super.key,
    required this.planName,
    required this.amountPkr,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMMM yyyy').format(DateTime.now());
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Receipt')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: LexoraColors.warningSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.receipt_long, color: LexoraColors.warning, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              'Sandbox receipt issued',
              style: GoogleFonts.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: LexoraColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'No real payment was charged. This is a test checkout record.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.warning),
            ),
            const SizedBox(height: 24),
            LexoraSurfaceBox(
              child: Column(
                children: [
                  _Row('Plan', planName),
                  const Divider(height: 22),
                  _Row('Amount', 'Rs. ${NumberFormat('#,###').format(amountPkr)}'),
                  const Divider(height: 22),
                  _Row('Date', dateStr),
                  const Divider(height: 22),
                  _Row('Reference', reference),
                  const Divider(height: 22),
                  const _Row('Mode', 'Sandbox / Test'),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Return home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String k;
  final String v;
  const _Row(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(k, style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted)),
        const Spacer(),
        Text(
          v,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: LexoraColors.navy,
          ),
        ),
      ],
    );
  }
}
