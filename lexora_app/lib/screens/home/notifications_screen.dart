import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/lexora_theme.dart';
import '../../providers/case_provider.dart';
import '../../widgets/lexora_components.dart';
import '../cases/case_workspace_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CaseProvider>().markAllNotificationsRead();
    });
  }

  Color _accentFor(String cat) {
    switch (cat) {
      case 'document':
      case 'report':
        return LexoraColors.success;
      case 'missing':
        return LexoraColors.warning;
      case 'billing':
        return LexoraColors.gold;
      default:
        return LexoraColors.navyLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<CaseProvider>().notifications;
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(title: const Text('Notifications')),
      body: notes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No notifications yet. Document analyses, missing items, and report updates will appear here.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: notes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final n = notes[i];
                return LexoraSurfaceBox(
                  padding: const EdgeInsets.all(14),
                  onTap: n.caseId != null
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CaseWorkspaceScreen(caseId: n.caseId!),
                            ),
                          );
                        }
                      : null,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(
                          color: _accentFor(n.category),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: GoogleFonts.manrope(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: LexoraColors.navy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              n.body,
                              style: GoogleFonts.inter(fontSize: 13, color: LexoraColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
