import 'package:flutter/material.dart';

import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenLectures,
    required this.onImport,
    required this.onExport,
  });

  final VoidCallback onOpenLectures, onImport, onExport;

  @override
  Widget build(BuildContext context) {
    const heading = EdgeInsets.symmetric(horizontal: AppSpace.xs);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.s, AppSpace.page, 0),
        children: [
          const Padding(padding: heading, child: SectionLabel('Lectures')),
          const SizedBox(height: AppSpace.s),
          _NavTile(
            icon: Icons.menu_book_outlined,
            title: 'Organize lectures',
            subtitle: 'Create, rename and delete lectures and words',
            onTap: onOpenLectures,
          ),
          const SizedBox(height: AppSpace.xl),
          const Padding(padding: heading, child: SectionLabel('Data')),
          const SizedBox(height: AppSpace.s),
          _NavTile(
            icon: Icons.file_download_outlined,
            title: 'Import lectures',
            subtitle: 'Add lectures from CSV files, one per file',
            onTap: onImport,
          ),
          const SizedBox(height: AppSpace.s10),
          _NavTile(
            icon: Icons.file_upload_outlined,
            title: 'Export lectures',
            subtitle: 'Save selected lectures as CSV files',
            onTap: onExport,
          ),
          const SizedBox(height: AppSpace.xl),
          const Padding(padding: heading, child: SectionLabel('More')),
          const SizedBox(height: AppSpace.s),
          const _Placeholder('More settings will appear here once they are defined.'),
        ],
      ),
    );
  }
}

/// Card-style row with an icon, two text lines and a chevron.
class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: SurfaceCard(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 76),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.l, vertical: AppSpace.s14),
                  child: Row(children: [
                    Container(
                      width: AppSize.touch,
                      height: AppSize.touch,
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                      ),
                      child: Icon(icon, size: 24, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpace.s14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: AppText.buttonLarge),
                          const SizedBox(height: 2),
                          Text(subtitle, style: AppText.bodySecondary),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 22, color: AppColors.muted),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Dashed box marking a slot that is not defined yet.
class _Placeholder extends StatelessWidget {
  const _Placeholder(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => DashedBorder(
        radius: AppRadius.card,
        color: AppColors.dashed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl, vertical: 28),
          child: Center(
            child: Text(text,
                textAlign: TextAlign.center,
                style: AppText.bodySecondary.copyWith(height: 1.4)),
          ),
        ),
      );
}
