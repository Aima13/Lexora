import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../models/lexora_models.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import 'document_detail_screen.dart';

class GlobalDocumentsScreen extends StatefulWidget {
  const GlobalDocumentsScreen({super.key});

  @override
  State<GlobalDocumentsScreen> createState() => _GlobalDocumentsScreenState();
}

class _GlobalDocumentsScreenState extends State<GlobalDocumentsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedFilter = 'all';
  bool _uploading = false;

  static const _filters = [
    ('all', 'All'),
    ('agreements', 'Agreements'),
    ('receipts', 'Receipts'),
    ('whatsapp', 'WhatsApp'),
    ('photos', 'Photos'),
    ('needs_review', 'Needs review'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<LexoraDocument> _applyFilter(List<LexoraDocument> docs) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return docs.where((d) {
      final matchesQuery = q.isEmpty ||
          d.originalFileName.toLowerCase().contains(q) ||
          d.documentCategory.toLowerCase().contains(q) ||
          (d.caseTitle ?? '').toLowerCase().contains(q);
      if (!matchesQuery) return false;
      switch (_selectedFilter) {
        case 'agreements':
          return d.documentCategory == 'rental_agreement' || d.documentCategory == 'contract';
        case 'receipts':
          return d.documentCategory == 'payment_receipt';
        case 'whatsapp':
          return d.documentCategory == 'whatsapp_screenshot' || d.documentCategory == 'email';
        case 'photos':
          return d.documentCategory == 'property_photo' || d.fileType == 'image';
        case 'needs_review':
          return d.processingStatus == 'needs_review' || d.processingStatus == 'failed';
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _pickAndUpload(String source) async {
    final cases = context.read<CaseProvider>().cases;
    if (cases.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a case first before uploading documents.')),
      );
      return;
    }

    String targetCaseId = cases.first.id;
    if (cases.length > 1) {
      final selected = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Attach document to case'),
          children: cases
              .map(
                (c) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, c.id),
                  child: Text(c.title),
                ),
              )
              .toList(),
        ),
      );
      if (selected == null) return;
      targetCaseId = selected;
    }

    String? filePath;
    String? fileName;

    if (source == 'camera') {
      final img = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
      if (img != null) {
        filePath = img.path;
        fileName = img.name;
      }
    } else {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'txt'],
      );
      if (result != null && result.files.single.path != null) {
        filePath = result.files.single.path!;
        fileName = result.files.single.name;
      }
    }

    if (filePath == null || fileName == null || !mounted) return;
    final caseProvider = context.read<CaseProvider>();
    setState(() => _uploading = true);
    try {
      await caseProvider.uploadDocument(
        caseId: targetCaseId,
        filePath: filePath,
        fileName: fileName,
      );
      if (mounted) {
        await caseProvider.loadAllDocuments();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploaded and analyzed "$fileName".')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    }
    if (mounted) setState(() => _uploading = false);
  }

  @override
  Widget build(BuildContext context) {
    final allDocs = context.watch<CaseProvider>().allDocuments;
    final docs = _applyFilter(allDocs);

    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.gold,
        onRefresh: () => context.read<CaseProvider>().loadAllDocuments(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Text(
              'Evidence Vault',
              style: GoogleFonts.playfairDisplay(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: LexoraColors.obsidian,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${allDocs.length} file(s) across your cases',
              style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
            ),
            const SizedBox(height: 14),
            // Search Bar (inspired by screenshot 3)
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search documents, receipts, or cases...',
                prefixIcon: const Icon(Icons.search_rounded, color: LexoraColors.goldBright),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            // Horizontal Filter Chips ("All", "Agreements", "Receipts", ...)
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final f = _filters[i];
                  final active = _selectedFilter == f.$1;
                  return ChoiceChip(
                    label: Text(f.$2),
                    selected: active,
                    selectedColor: LexoraColors.gold,
                    backgroundColor: LexoraColors.surface,
                    side: BorderSide(
                      color: active ? LexoraColors.gold : LexoraColors.border,
                    ),
                    labelStyle: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? LexoraColors.onGold : LexoraColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _selectedFilter = f.$1),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: _uploading ? null : () => _pickAndUpload('file'),
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: const Text('Upload file'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: _uploading ? null : () => _pickAndUpload('camera'),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Scan photo'),
                  ),
                ),
              ],
            ),
            if (_uploading) ...[
              const SizedBox(height: 14),
              LexoraFeedbackBanner.info('Uploading and extracting document facts...'),
            ],
            const SizedBox(height: 18),
            if (docs.isEmpty)
              LexoraSurfaceBox(
                radius: 14,
                child: Text(
                  allDocs.isEmpty
                      ? 'No documents uploaded yet. Upload rental agreements, payment receipts, contracts, or WhatsApp screenshots.'
                      : 'No documents match your search or selected filter.',
                  style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
                ),
              )
            else
              ...docs.map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DocumentTile(doc: d),
                  )),
          ],
        ),
      ),
    );
  }
}

class DocumentTile extends StatelessWidget {
  final LexoraDocument doc;
  final VoidCallback? onChanged;

  const DocumentTile({super.key, required this.doc, this.onChanged});

  Color _statusColor() {
    switch (doc.processingStatus) {
      case 'analysis_complete':
        return LexoraColors.success;
      case 'needs_review':
        return LexoraColors.warning;
      case 'failed':
        return LexoraColors.danger;
      default:
        return LexoraColors.goldBright;
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = doc.originalFileName.isNotEmpty ? doc.originalFileName[0].toUpperCase() : 'D';
    return LexoraSurfaceBox(
      radius: 14,
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DocumentDetailScreen(document: doc)),
        ).then((_) => onChanged?.call());
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: LexoraColors.goldSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LexoraColors.gold.withValues(alpha: 0.35)),
            ),
            child: Center(
              child: Text(
                initial,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: LexoraColors.goldBright,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.originalFileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: LexoraColors.obsidian,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${doc.categoryLabel}${doc.caseTitle != null ? " · ${doc.caseTitle}" : ""}',
                  style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                ),
                const SizedBox(height: 5),
                StatusDotLabel(label: doc.statusLabel, color: _statusColor()),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 19, color: LexoraColors.textMuted),
        ],
      ),
    );
  }
}
