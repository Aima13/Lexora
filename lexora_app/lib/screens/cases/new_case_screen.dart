import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import 'intake_chat_screen.dart';

/// Two-step case creation matching `14_NewCase.html` and `15_NewCase2.html`.
class NewCaseScreen extends StatefulWidget {
  final String initialCategory;
  const NewCaseScreen({super.key, this.initialCategory = 'rental'});

  @override
  State<NewCaseScreen> createState() => _NewCaseScreenState();
}

class _NewCaseScreenState extends State<NewCaseScreen> {
  int _step = 1;
  bool _submitting = false;
  String? _error;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _otherPartyCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _timePeriodCtrl = TextEditingController();
  final _outcomeCtrl = TextEditingController();

  late String _category;
  DateTimeRange? _selectedRange;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _selectedRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
      helpText: 'Select dispute time period',
      saveText: 'Apply',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: LexoraColors.gold,
            onPrimary: LexoraColors.onGold,
            secondary: LexoraColors.goldBright,
            surface: LexoraColors.surface,
            onSurface: LexoraColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      final fmt = DateFormat('d MMM yyyy');
      setState(() {
        _selectedRange = picked;
        _timePeriodCtrl.text = picked.start.isAtSameMomentAs(picked.end)
            ? fmt.format(picked.start)
            : '${fmt.format(picked.start)} – ${fmt.format(picked.end)}';
      });
    }
  }

  static const _categories = [
    ('rental', 'Rental dispute'),
    ('payment', 'Payment dispute'),
    ('employment', 'Employment dispute'),
    ('contract', 'Contract dispute'),
    ('other', 'Other'),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _otherPartyCtrl.dispose();
    _amountCtrl.dispose();
    _timePeriodCtrl.dispose();
    _outcomeCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    setState(() => _error = null);
    if (_titleCtrl.text.trim().length < 3) {
      setState(() => _error = 'Enter a short case title (at least 3 characters).');
      return;
    }
    if (_descCtrl.text.trim().length < 5) {
      setState(() => _error = 'Briefly describe what happened.');
      return;
    }
    setState(() => _step = 2);
  }

  Future<void> _submit({bool isDraft = false}) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0;
      final created = await context.read<CaseProvider>().createCase(
            title: _titleCtrl.text.trim(),
            category: _category,
            description: _descCtrl.text.trim(),
            otherPartyName: _otherPartyCtrl.text.trim(),
            disputeAmount: amount,
            timePeriod: _timePeriodCtrl.text.trim(),
            desiredOutcome: _outcomeCtrl.text.trim(),
            isDraft: isDraft,
          );
      if (!mounted) return;
      if (isDraft) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => IntakeChatScreen(caseId: created.id, caseTitle: created.title),
          ),
        );
      }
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
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: Text('Step $_step of 2'),
        actions: [
          if (_step == 2)
            TextButton(
              onPressed: _submitting ? null : () => _submit(isDraft: true),
              child: const Text('Save draft'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _step == 1 ? 0.5 : 1.0,
                minHeight: 5,
                backgroundColor: LexoraColors.border,
                valueColor: const AlwaysStoppedAnimation(LexoraColors.navy),
              ),
            ),
            const SizedBox(height: 20),
            if (_error != null) ...[
              LexoraFeedbackBanner.error(_error!),
              const SizedBox(height: 14),
            ],
            if (_step == 1) ...[
              Text(
                'What happened?',
                style: GoogleFonts.manrope(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: LexoraColors.navy,
                ),
              ),
              const SizedBox(height: 18),
              Text('Case title', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(hintText: 'e.g. Security Deposit Dispute'),
              ),
              const SizedBox(height: 18),
              Text('Category', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final selected = _category == cat.$1;
                  return ChoiceChip(
                    label: Text(cat.$2),
                    selected: selected,
                    selectedColor: LexoraColors.gold,
                    backgroundColor: LexoraColors.surface,
                    labelStyle: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected ? LexoraColors.onGold : LexoraColors.textPrimary,
                    ),
                    side: BorderSide(
                      color: selected ? LexoraColors.navy : LexoraColors.border,
                    ),
                    onSelected: (_) => setState(() => _category = cat.$1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text('Short description', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _descCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Briefly explain the situation in your own words...',
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _nextStep,
                child: const Text('Continue'),
              ),
            ] else ...[
              Text(
                'A few details',
                style: GoogleFonts.manrope(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: LexoraColors.navy,
                ),
              ),
              const SizedBox(height: 18),
              Text('Other party', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _otherPartyCtrl,
                decoration: const InputDecoration(hintText: 'Name of landlord, client, or employer'),
              ),
              const SizedBox(height: 16),
              Text('Amount in dispute (PKR)', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'e.g. 80000'),
              ),
              const SizedBox(height: 16),
              Text('Time period', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _timePeriodCtrl,
                readOnly: true,
                onTap: _pickDateRange,
                decoration: InputDecoration(
                  hintText: 'Tap to pick start & end dates',
                  prefixIcon: const Icon(Icons.calendar_today_outlined, size: 19, color: LexoraColors.navy),
                  suffixIcon: _timePeriodCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear dates',
                          icon: const Icon(Icons.close, size: 18, color: LexoraColors.textMuted),
                          onPressed: () {
                            setState(() {
                              _selectedRange = null;
                              _timePeriodCtrl.clear();
                            });
                          },
                        )
                      : const Icon(Icons.arrow_drop_down, color: LexoraColors.textMuted),
                ),
              ),
              const SizedBox(height: 16),
              Text('Desired outcome', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _outcomeCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'What would you like to achieve?',
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitting ? null : () => _submit(isDraft: false),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.onGold),
                      )
                    : const Text('Create Case'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _submitting ? null : () => setState(() => _step = 1),
                child: const Text('Back'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
