import 'package:flutter/material.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// All lectures: open, rename, delete, or create a new one.
class LecturesScreen extends StatelessWidget {
  const LecturesScreen({
    super.key,
    required this.lectures,
    required this.onRename,
    required this.onDelete,
    required this.onOpen,
    required this.onNew,
  });

  final Stream<List<LectureInfo>> lectures;
  final Future<void> Function(int id, String name) onRename;
  final Future<void> Function(int id) onDelete;
  final ValueChanged<Lecture> onOpen;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Organize lectures')),
      floatingActionButton: AppFab(label: 'New lecture', onPressed: onNew),
      body: StreamBuilder<List<LectureInfo>>(
        stream: lectures,
        builder: (context, snap) {
          final items = snap.data;
          if (items == null) return const SizedBox.shrink();
          if (items.isEmpty) {
            return const EmptyHint(
                'No lectures yet. Create the first one with the button below.');
          }
          return ListView.separated(
            // Bottom space keeps the FAB off the last row.
            padding: const EdgeInsets.fromLTRB(
                AppSpace.page, AppSpace.s, AppSpace.page, 110),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s10),
            itemBuilder: (context, i) {
              final info = items[i];
              return _LectureRow(
                info: info,
                onOpen: () => onOpen(info.lecture),
                onRename: () => showAppDialog(
                    context,
                    _RenameDialog(
                        name: info.lecture.name,
                        onSave: (name) => onRename(info.lecture.id, name))),
                onDelete: () => showAppDialog(
                    context,
                    AppDialog(
                      title: 'Delete “${info.lecture.name}”?',
                      content: Text(
                        info.cardCount == 0
                            ? 'This cannot be undone.'
                            : 'This also removes its '
                                '${countLabel(info.cardCount, 'word')}. '
                                'This cannot be undone.',
                        style: AppText.body
                            .copyWith(height: 1.45, color: AppColors.textSecondary),
                      ),
                      confirmLabel: 'Delete',
                      destructive: true,
                      onConfirm: () => onDelete(info.lecture.id),
                    )),
              );
            },
          );
        },
      ),
    );
  }
}

class _LectureRow extends StatelessWidget {
  const _LectureRow({
    required this.info,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final LectureInfo info;
  final VoidCallback onOpen, onRename, onDelete;

  @override
  Widget build(BuildContext context) {
    final name = info.lecture.name;
    final subtitle = countLabel(info.cardCount, 'word');

    return SurfaceCard(
      child: Material(
        type: MaterialType.transparency,
        child: Row(children: [
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, AppSpace.s, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.buttonLarge),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySecondary),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Rename $name',
            icon: const Icon(Icons.edit_outlined, size: 22),
            color: AppColors.textSecondary,
            onPressed: onRename,
          ),
          IconButton(
            tooltip: 'Delete $name',
            icon: const Icon(Icons.delete_outline, size: 22),
            color: AppColors.errorText,
            onPressed: onDelete,
          ),
          const SizedBox(width: 6),
        ]),
      ),
    );
  }
}

/// Rename dialog; Save stays disabled while the name is empty.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.name, required this.onSave});

  final String name;
  final ValueChanged<String> onSave;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String get _name => controller.text.trim();

  void _save() => widget.onSave(_name);

  @override
  Widget build(BuildContext context) => AppDialog(
        title: 'Rename lecture',
        confirmLabel: 'Save',
        onConfirm: _name.isEmpty ? null : _save,
        content: LabeledField(
          label: 'Lecture name',
          controller: controller,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) {
            if (_name.isEmpty) return;
            _save();
            Navigator.pop(context);
          },
        ),
      );
}
