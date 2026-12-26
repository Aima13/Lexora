import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/lexora_theme.dart';
import '../../widgets/lexora_components.dart';

/// Payment proof receipt screen showing honest `Pending verification` status.
class ReceiptScreen extends StatelessWidget {
  final String planName;
  final int amountPkr;
  final String reference;
  final String paymentMethod;
  final String transactionId;
  final bool isPendingVerification;

  const ReceiptScreen({
    super.key,
    required this.planName,
    required this.amountPkr,
    required this.reference,
    this.paymentMethod = 'Sandbox',
    this.transactionId = '',
    this.isPendingVerification = false,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMMM yyyy').format(DateTime.now());
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Payment Receipt')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: LexoraColors.warningSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                color: LexoraColors.warning,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isPendingVerification ? 'Verification pending' : 'Sandbox receipt issued',
              style: GoogleFonts.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: LexoraColors.obsidian,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isPendingVerification
                  ? 'Your transaction ID and screenshot have been submitted. An admin will verify and activate your plan shortly.'
                  : 'No real payment was charged. This is a test checkout record.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.warning),
            ),
            const SizedBox(height: 24),
            LexoraSurfaceBox(
              radius: 14,
              child: Column(
                children: [
                  _Row('Plan', planName),
                  const Divider(height: 20),
                  _Row('Method', paymentMethod),
                  const Divider(height: 20),
                  _Row('Amount', 'Rs. ${NumberFormat('#,###').format(amountPkr)}'),
                  if (transactionId.isNotEmpty) ...[
                    const Divider(height: 20),
                    _Row('TRX ID', transactionId),
                  ],
                  const Divider(height: 20),
                  _Row('Date', dateStr),
                  const Divider(height: 20),
                  _Row('Reference', reference),
                  const Divider(height: 20),
                  _Row('Status', isPendingVerification ? 'Pending verification' : 'Sandbox'),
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
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: LexoraColors.obsidian,
            ),
          ),
        ),
      ],
    );
  }
}
