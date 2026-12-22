import 'package:flutter/material.dart';

import '../db.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../ui/widgets.dart';

/// All lectures: open, rename, delete, or create a new one.
/// Holding a row selects it, to delete several at once.
class LecturesScreen extends StatefulWidget {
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
  State<LecturesScreen> createState() => _LecturesScreenState();
}

class _LecturesScreenState extends State<LecturesScreen> {
  final selected = <int>{};

  void _toggle(int id) => setState(() {
        if (!selected.remove(id)) selected.add(id);
      });

  void _clear() => setState(selected.clear);

  /// True once the lectures are deleted.
  Future<bool> _delete(List<LectureInfo> doomed) async {
    final single = doomed.length == 1;
    final words = doomed.fold(0, (n, l) => n + l.cardCount);
    final confirmed = await confirmDelete(
      context,
      single
          ? 'Delete “${doomed.single.lecture.name}”?'
          : 'Delete ${countLabel(doomed.length, 'lecture')}?',
      words == 0
          ? 'This cannot be undone.'
          : 'This also removes ${single ? 'its' : 'their'} '
              '${countLabel(words, 'word')}. This cannot be undone.',
    );
    if (!confirmed) return false;
    for (final l in doomed) {
      await widget.onDelete(l.lecture.id);
    }
    return true;
  }

  Future<void> _deleteSelected(List<LectureInfo> doomed) async {
    if (await _delete(doomed) && mounted) _clear();
  }

  void _edit(LectureInfo info) => showAppDialog(
      context,
      _RenameDialog(
          name: info.lecture.name,
          onSave: (name) => widget.onRename(info.lecture.id, name),
          onDelete: () => _delete([info])));

  @override
  Widget build(BuildContext context) => StreamBuilder<List<LectureInfo>>(
        stream: widget.lectures,
        builder: (context, snap) {
          final items = snap.data;
          final chosen = [
            for (final l in items ?? const <LectureInfo>[])
              if (selected.contains(l.lecture.id)) l,
          ];
          final selecting = chosen.isNotEmpty;
          return PopScope(
            canPop: !selecting,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _clear();
            },
            child: Scaffold(
              appBar: selecting
                  ? selectionAppBar(count: chosen.length, onClear: _clear)
                  : AppBar(title: const Text('Organize lectures')),
              floatingActionButton: selecting
                  ? AppFab(
                      label: 'Delete',
                      icon: Icons.delete_outline,
                      destructive: true,
                      onPressed: () => _deleteSelected(chosen))
                  : AppFab(label: 'New lecture', onPressed: widget.onNew),
              body: _list(context, items, selecting),
            ),
          );
        },
      );

  Widget _list(
      BuildContext context, List<LectureInfo>? items, bool selecting) {
    if (items == null) return const SizedBox.shrink();
    if (items.isEmpty) {
      return const EmptyHint(
          'No lectures yet. Create the first one with the button below.');
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(AppSpace.page, AppSpace.s, AppSpace.page,
          listBottomPadding(context)),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s10),
      itemBuilder: (context, i) {
        final info = items[i];
        final id = info.lecture.id;
        return _LectureRow(
          info: info,
          selecting: selecting,
          selected: selected.contains(id),
          onTap: () => selecting ? _toggle(id) : widget.onOpen(info.lecture),
          onLongPress: () => _toggle(id),
          onRename: () => _edit(info),
        );
      },
    );
  }
}

class _LectureRow extends StatelessWidget {
  const _LectureRow({
    required this.info,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onRename,
  });

  final LectureInfo info;
  final bool selecting, selected;
  final VoidCallback onTap, onLongPress, onRename;

  @override
  Widget build(BuildContext context) {
    final name = info.lecture.name;
    final subtitle = countLabel(info.cardCount, 'word');

    return SurfaceCard(
      child: Ink(
        color: selected ? AppColors.primaryTint : null,
        child: Row(children: [
          Expanded(
            child: Semantics(
              selected: selected,
              child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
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
          ),
          SizedBox.square(
            dimension: AppSize.iconButton,
            child: selecting
                ? Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color:
                        selected ? AppColors.primary : AppColors.textSecondary,
                  )
                : IconButton(
                    tooltip: 'Rename $name',
                    icon: const Icon(Icons.edit_outlined, size: 22),
                    color: AppColors.textSecondary,
                    onPressed: onRename,
                  ),
          ),
          const SizedBox(width: 6),
        ]),
      ),
    );
  }
}

/// Rename dialog; Save stays disabled while the name is empty.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog(
      {required this.name, required this.onSave, required this.onDelete});

  final String name;
  final ValueChanged<String> onSave;

  /// Asks first; true once deleted.
  final Future<bool> Function() onDelete;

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

  Future<void> _delete() async {
    if (await widget.onDelete() && mounted) Navigator.pop(context);
  }

  VoidCallback? get _onConfirm => _name.isEmpty ? null : _save;

  @override
  Widget build(BuildContext context) => AppDialog(
        title: 'Rename lecture',
        confirmLabel: 'Save',
        onConfirm: _onConfirm,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              label: 'Lecture name',
              controller: controller,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => AppDialog.confirm(context, _onConfirm),
            ),
            const SizedBox(height: AppSpace.s14),
            DeleteButton(label: 'Delete lecture', onPressed: _delete),
          ],
        ),
      );
}
