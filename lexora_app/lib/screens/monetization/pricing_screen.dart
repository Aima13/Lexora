import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';
import 'receipt_screen.dart';

/// Plans & Sandbox Checkout matching `22_Pricing.html`.
class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  List<Map<String, dynamic>> _plans = [];
  bool _loading = true;
  bool _busy = false;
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
      _notice = data['notice']?.toString();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _checkout(Map<String, dynamic> plan) async {
    final serviceType = plan['serviceType']?.toString();
    if (serviceType == null) return;
    final authProvider = context.read<AuthProvider>();
    setState(() => _busy = true);
    try {
      final res = await ApiClient.instance.postJson('/subscription/checkout', {
        'serviceType': serviceType,
      });
      await authProvider.refreshUser();
      if (!mounted) return;
      final payment = Map<String, dynamic>.from(res['payment'] as Map);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReceiptScreen(
            planName: (payment['planLabel'] ?? plan['name']).toString(),
            amountPkr: (payment['amount'] as num?)?.toInt() ?? 0,
            reference: (payment['providerReference'] ?? 'TEST-0001').toString(),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Plans')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: LexoraColors.navy))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Sample prices in PKR',
                  style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
                ),
                const SizedBox(height: 12),
                if (_notice != null) ...[
                  LexoraFeedbackBanner.warning(_notice!),
                  const SizedBox(height: 16),
                ],
                ..._plans.map((p) {
                  final price = (p['pricePkr'] as num?)?.toInt() ?? 0;
                  final period = p['period']?.toString() ?? '';
                  final isFree = p['serviceType'] == null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LexoraSurfaceBox(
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
                                    color: LexoraColors.navy,
                                  ),
                                ),
                              ),
                              Text(
                                'Rs. $price$period',
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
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
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 42)),
                              onPressed: _busy ? null : () => _checkout(p),
                              child: const Text('Select (Sandbox checkout)'),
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
