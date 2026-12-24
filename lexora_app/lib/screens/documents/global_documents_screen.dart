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
  bool _uploading = false;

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
    final docs = context.watch<CaseProvider>().allDocuments;
    return SafeArea(
      child: RefreshIndicator(
        color: LexoraColors.navy,
        onRefresh: () => context.read<CaseProvider>().loadAllDocuments(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          children: [
            Text(
              'Documents',
              style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: LexoraColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _uploading ? null : () => _pickAndUpload('file'),
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: const Text('Upload file'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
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
                child: Text(
                  'No documents uploaded yet. Upload rental agreements, payment receipts, contracts, or WhatsApp screenshots.',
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
        return LexoraColors.navyLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LexoraSurfaceBox(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DocumentDetailScreen(document: doc),
          ),
        ).then((_) => onChanged?.call());
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: LexoraColors.canvas,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: LexoraColors.border),
            ),
            child: Icon(
              doc.fileType == 'pdf' ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
              color: LexoraColors.navy,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.originalFileName,
                  style: GoogleFonts.manrope(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: LexoraColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${doc.categoryLabel}${doc.caseTitle != null ? " · ${doc.caseTitle}" : ""}',
                  style: GoogleFonts.inter(fontSize: 12, color: LexoraColors.textMuted),
                ),
                const SizedBox(height: 6),
                StatusDotLabel(label: doc.statusLabel, color: _statusColor()),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: LexoraColors.textMuted),
        ],
      ),
    );
  }
}
