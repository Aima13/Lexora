import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../widgets/lexora_components.dart';
import 'payment_checkout_screen.dart';

/// Plans screen routing paid selections into EasyPaisa / JazzCash proof checkout.
class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  List<Map<String, dynamic>> _plans = [];
  Map<String, dynamic> _paymentAccounts = {};
  bool _loading = true;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    try {
      final data = await ApiClient.instance.getJson('/subscription');
      _plans = ((data['plans'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (data['paymentAccounts'] is Map) {
        _paymentAccounts = Map<String, dynamic>.from(data['paymentAccounts'] as Map);
      }
      _notice = data['notice']?.toString();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: LexoraColors.navy))
          : ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(
                  'Pay securely via EasyPaisa or JazzCash',
                  style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
                ),
                const SizedBox(height: 12),
                if (_notice != null) ...[
                  LexoraFeedbackBanner.info(_notice!),
                  const SizedBox(height: 16),
                ],
                ..._plans.map((p) {
                  final price = (p['pricePkr'] as num?)?.toInt() ?? 0;
                  final period = p['period']?.toString() ?? '';
                  final isFree = p['serviceType'] == null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LexoraSurfaceBox(
                      radius: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p['name'].toString(),
                                  style: GoogleFonts.manrope(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: LexoraColors.obsidian,
                                  ),
                                ),
                              ),
                              Text(
                                'Rs. $price$period',
                                style: GoogleFonts.manrope(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: LexoraColors.navy,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p['description'].toString(),
                            style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                          ),
                          if (!isFree) ...[
                            const SizedBox(height: 14),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 44),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentCheckoutScreen(
                                      plan: p,
                                      paymentAccounts: _paymentAccounts,
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Pay with EasyPaisa / JazzCash'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
