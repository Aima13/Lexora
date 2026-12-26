import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../widgets/lexora_components.dart';
import 'receipt_screen.dart';

/// Manual EasyPaisa / JazzCash payment verification screen:
/// Displays prototype Pakistani wallet account details, accepts Transaction (Transcript) ID
/// and a payment confirmation screenshot, and submits to `POST /api/subscription/submit-proof`.
class PaymentCheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> plan;
  final Map<String, dynamic> paymentAccounts;

  const PaymentCheckoutScreen({
    super.key,
    required this.plan,
    required this.paymentAccounts,
  });

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  String _method = 'easypaisa';
  final _trxCtrl = TextEditingController();
  final _senderCtrl = TextEditingController();
  File? _screenshot;
  String? _screenshotName;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _trxCtrl.dispose();
    _senderCtrl.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _activeAccount {
    final map = widget.paymentAccounts[_method];
    if (map is Map) return Map<String, dynamic>.from(map);
    if (_method == 'jazzcash') {
      return {
        'name': 'JazzCash',
        'accountTitle': 'Lexora LegalTech (Demo)',
        'accountNumber': '0300-0005678',
      };
    }
    return {
      'name': 'EasyPaisa',
      'accountTitle': 'Lexora LegalTech (Demo)',
      'accountNumber': '0345-0001234',
    };
  }

  Future<void> _pickScreenshot() async {
    final img = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (img != null && mounted) {
      setState(() {
        _screenshot = File(img.path);
        _screenshotName = img.name;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    final trx = _trxCtrl.text.trim();
    if (trx.length < 4) {
      setState(() => _error = 'Enter your EasyPaisa / JazzCash transaction (transcript) ID.');
      return;
    }
    if (_screenshot == null || _screenshotName == null) {
      setState(() => _error = 'Upload a screenshot of your payment confirmation.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final res = await ApiClient.instance.uploadFile(
        path: '/subscription/submit-proof',
        filePath: _screenshot!.path,
        fileName: _screenshotName!,
        fieldName: 'screenshot',
        fields: {
          'serviceType': widget.plan['serviceType'].toString(),
          'paymentMethod': _method,
          'transactionId': trx,
          if (_senderCtrl.text.trim().isNotEmpty) 'senderNumber': _senderCtrl.text.trim(),
        },
      );

      if (!mounted) return;
      final payment = Map<String, dynamic>.from(res['payment'] as Map);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ReceiptScreen(
            planName: (payment['planLabel'] ?? widget.plan['name']).toString(),
            amountPkr: (payment['amount'] as num?)?.toInt() ?? 0,
            reference: (payment['providerReference'] ?? '').toString(),
            paymentMethod: _method == 'jazzcash' ? 'JazzCash' : 'EasyPaisa',
            transactionId: trx,
            isPendingVerification: true,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final price = (widget.plan['pricePkr'] as num?)?.toInt() ?? 0;
    final acc = _activeAccount;
    final isEasy = _method == 'easypaisa';
    final accent = isEasy ? const Color(0xFF0A8F55) : const Color(0xFFB3261E);

    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Complete payment')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 32),
          children: [
            // Plan Summary Header
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: LexoraColors.cardDark,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.plan['name'].toString(),
                          style: GoogleFonts.manrope(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.obsidian,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.plan['period']?.toString().isNotEmpty == true
                              ? 'Billing: ${widget.plan['period']}'
                              : 'One-time fee',
                          style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.onNavyMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rs. ${NumberFormat('#,###').format(price)}',
                    style: GoogleFonts.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: LexoraColors.goldBright,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Select payment method',
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: LexoraColors.obsidian,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _WalletChoiceCard(
                    title: 'EasyPaisa',
                    subtitle: 'Mobile wallet',
                    selected: isEasy,
                    accent: const Color(0xFF0A8F55),
                    icon: Icons.account_balance_wallet_outlined,
                    onTap: () => setState(() => _method = 'easypaisa'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _WalletChoiceCard(
                    title: 'JazzCash',
                    subtitle: 'Mobile wallet',
                    selected: !isEasy,
                    accent: const Color(0xFFB3261E),
                    icon: Icons.phone_android_rounded,
                    onTap: () => setState(() => _method = 'jazzcash'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Prototype Wallet Account Details
            LexoraSurfaceBox(
              radius: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${acc['name']} · DEMO ACCOUNT',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Account title: ${acc['accountTitle']}',
                    style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          acc['accountNumber'].toString(),
                          style: GoogleFonts.manrope(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: LexoraColors.obsidian,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: acc['accountNumber'].toString()));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied ${acc['accountNumber']}')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Prototype Pakistani number for testing & demonstration — do not send real money.',
                    style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.warning),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (_error != null) ...[
              LexoraFeedbackBanner.error(_error!),
              const SizedBox(height: 14),
            ],
            Text(
              'Transaction / Transcript ID (TRX ID) *',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _trxCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.tag_rounded, color: LexoraColors.navy),
                hintText: 'e.g. 241298765432',
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Sender mobile number (optional)',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _senderCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.phone_outlined, color: LexoraColors.navy),
                hintText: '03XX-XXXXXXX',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Payment screenshot *',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickScreenshot,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LexoraColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _screenshot != null ? LexoraColors.success : LexoraColors.border,
                    width: 1.2,
                  ),
                ),
                child: _screenshot == null
                    ? Column(
                        children: [
                          const Icon(Icons.add_photo_alternate_outlined, size: 32, color: LexoraColors.navy),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to attach payment screenshot',
                            style: GoogleFonts.manrope(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: LexoraColors.navy,
                            ),
                          ),
                          Text(
                            'JPG, PNG or WEBP confirmation image',
                            style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _screenshot!,
                              width: 58,
                              height: 58,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _screenshotName ?? 'screenshot.png',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: LexoraColors.navy,
                                  ),
                                ),
                                Text(
                                  'Tap to change screenshot',
                                  style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.success),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.check_circle, color: LexoraColors.success),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.onGold),
                    )
                  : const Text('Submit for Verification'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

  const _WalletChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.08) : LexoraColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : LexoraColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? accent : LexoraColors.textMuted, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: selected ? accent : LexoraColors.obsidian,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(fontSize: 11, color: LexoraColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
