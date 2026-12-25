import 'package:flutter/material.dart';

import '../session.dart';
import 'theme.dart';
import 'tokens.dart';

// ---- Labels -------------------------------------------------------------

extension LangLabel on Lang {
  String get label => switch (this) {
        Lang.hanzi => 'Hanzi',
        Lang.pinyin => 'Pinyin',
        Lang.german => 'German',
      };
}

extension DirectionLabel on Direction {
  /// e.g. "Hanzi → German"
  String get label => '${from.label} → ${to.label}';
}

/// "1 card" / "3 cards".
String countLabel(int n, String noun) => n == 1 ? '1 $noun' : '$n ${noun}s';

// ---- Layout -------------------------------------------------------------

/// White card with a 1 px border; the basic surface of every screen.
/// Ink of tappable children (InkWell, ListTile) shows on it.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.radius = AppRadius.card,
    this.padding,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

/// Rounded dashed outline around [child] (placeholders, the hint button).
class DashedBorder extends StatelessWidget {
  const DashedBorder({
    super.key,
    required this.radius,
    required this.color,
    this.width = 2,
    this.child,
  });

  final double radius, width;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashedBorderPainter(radius, color, width),
        child: child,
      );
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter(this.radius, this.color, this.width);
  final double radius, width;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
              Offset.zero & size, Radius.circular(radius))
          .deflate(width / 2));
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.radius != radius || old.color != color || old.width != width;
}

/// Small uppercase heading, e.g. "SESSION SETUP".
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppText.labelCaps);
}

/// Centered muted text for empty lists.
class EmptyHint extends StatelessWidget {
  const EmptyHint(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpace.xxl, horizontal: AppSpace.xl),
        child: Center(
            child: Text(text,
                textAlign: TextAlign.center, style: AppText.body.copyWith(color: AppColors.muted))),
      );
}

/// Title with a smaller line below (lecture words header, summary header).
class TitleWithSubtitle extends StatelessWidget {
  const TitleWithSubtitle(this.title, this.subtitle,
      {super.key, this.titleStyle, this.subtitleStyle});

  final String title, subtitle;
  final TextStyle? titleStyle, subtitleStyle;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle ?? AppText.pageTitle),
          Text(subtitle, style: subtitleStyle ?? AppText.caption),
        ],
      );
}

/// Checkbox row for picking a lecture.
class LectureCheckTile extends StatelessWidget {
  const LectureCheckTile({
    super.key,
    required this.name,
    required this.cardCount,
    required this.selected,
    required this.onChanged,
  });

  final String name;
  final int cardCount;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: CheckboxListTile(
          value: selected,
          onChanged: (on) => onChanged(on == true),
          title: Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.buttonLarge),
          subtitle: Text(countLabel(cardCount, 'word'),
              style: AppText.bodySecondary),
        ),
      );
}

// ---- Text ---------------------------------------------------------------

/// Hanzi, always tagged zh-Hans and set in a Simplified-Chinese font.
class HanziText extends StatelessWidget {
  const HanziText(this.text,
      {super.key,
      this.size = 19,
      this.weight = FontWeight.w500,
      this.serif = false,
      this.color = AppColors.text});

  final String text;
  final double size;
  final FontWeight weight;
  final bool serif;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(text,
      style: AppText.hanzi(size, weight: weight, serif: serif, color: color));
}

// ---- Inputs and dialogs ---------------------------------------------------

/// Small label above a themed text field. [hanzi] switches to the hanzi font.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.hanzi = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool hanzi, autofocus;
  final ValueChanged<String>? onChanged, onSubmitted;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppText.label),
          const SizedBox(height: AppSpace.s6),
          TextField(
            controller: controller,
            autofocus: autofocus,
            autocorrect: false,
            style: hanzi ? AppText.hanzi(18, weight: FontWeight.w400) : AppText.input,
            decoration: InputDecoration(hintText: hint),
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: textInputAction,
          ),
        ],
      );
}

Future<T?> showAppDialog<T>(BuildContext context, Widget dialog) =>
    showDialog<T>(
        context: context, barrierColor: AppColors.scrim, builder: (_) => dialog);

/// Modal with a title, optional content, and an equal-width Cancel / confirm row.
/// Cancel closes it; confirm runs [onConfirm] and then closes it. A null
/// [onConfirm] disables the confirm button. [destructive] makes it red.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    this.content,
    required this.confirmLabel,
    required this.onConfirm,
    this.destructive = false,
    this.cancelLabel = 'Cancel',
  });

  final String title, confirmLabel, cancelLabel;
  final Widget? content;
  final VoidCallback? onConfirm;
  final bool destructive;

  /// Runs [onConfirm] and closes the dialog, like the confirm button; does
  /// nothing when [onConfirm] is null. For submitting from a text field.
  static void confirm(BuildContext context, VoidCallback? onConfirm) {
    if (onConfirm == null) return;
    onConfirm();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppText.pageTitle),
              if (content != null) ...[
                const SizedBox(height: AppSpace.s14),
                content!,
              ],
              const SizedBox(height: AppSpace.xl),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(cancelLabel),
                  ),
                ),
                const SizedBox(width: AppSpace.s10),
                Expanded(
                  child: FilledButton(
                    // Narrow padding keeps a two-word label on one line.
                    style: (destructive ? AppButtons.destructive : const ButtonStyle())
                        .merge(FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.s))),
                    onPressed:
                        onConfirm == null ? null : () => confirm(context, onConfirm),
                    child: Text(confirmLabel),
                  ),
                ),
              ]),
            ],
          ),
        ),
      );
}

/// Extended floating action button with the blue glow of the prototype.
class AppFab extends StatelessWidget {
  const AppFab(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon = Icons.add,
      this.destructive = false});

  final String label;
  final VoidCallback onPressed;
  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.fab),
          boxShadow: destructive ? null : const [AppShadow.fab],
        ),
        child: FloatingActionButton.extended(
          heroTag: null, // several screens each have one
          onPressed: onPressed,
          backgroundColor: destructive ? AppColors.destructive : null,
          icon: Icon(icon),
          label: Text(label),
        ),
      );
}

// ---- Deleting and selecting ------------------------------------------------

/// Asks before deleting; true if the user confirmed.
Future<bool> confirmDelete(
    BuildContext context, String title, String message) async {
  var confirmed = false;
  await showAppDialog(
      context,
      AppDialog(
        title: title,
        content: Text(message,
            style: AppText.body
                .copyWith(height: 1.45, color: AppColors.textSecondary)),
        confirmLabel: 'Delete',
        destructive: true,
        onConfirm: () => confirmed = true,
      ));
  return confirmed;
}

/// The delete button inside an editor dialog.
class DeleteButton extends StatelessWidget {
  const DeleteButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: AppColors.errorText),
        icon: const Icon(Icons.delete_outline, size: 20),
        label: Text(label),
      );
}

/// Replaces the app bar while rows are selected.
AppBar selectionAppBar(
        {required int count,
        required VoidCallback onClear,
        double? toolbarHeight}) =>
    AppBar(
      toolbarHeight: toolbarHeight,
      leading: IconButton(
        tooltip: 'Cancel selection',
        icon: const Icon(Icons.close),
        onPressed: onClear,
      ),
      title: Text('$count selected'),
    );

/// Bottom padding of a list that scrolls clear of the floating button, which
/// sits above the system's own bottom inset.
double listBottomPadding(BuildContext context) =>
    AppSpace.fabClearance + MediaQuery.paddingOf(context).bottom;

// ---- Cards and results ------------------------------------------------------

/// Round tinted check (right) or cross (wrong); shape differs, not only colour.
class ResultBadge extends StatelessWidget {
  const ResultBadge({super.key, required this.right, this.size = AppSize.badge});

  final bool right;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: right ? 'Right' : 'Wrong',
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: right ? AppColors.successTint : AppColors.errorTint,
          ),
          child: Icon(
            right ? Icons.check : Icons.close,
            size: size * 0.6,
            color: right ? AppColors.successText : AppColors.errorText,
          ),
        ),
      );
}

/// One row of [CardTable]. [tint] colours the row, [trailing] fills the extra column.
class CardRow {
  const CardRow(this.german, this.pinyin, this.hanzi, {this.tint, this.trailing});

  final String german, pinyin, hanzi;
  final Color? tint;
  final Widget? trailing;
}

/// German / Pinyin / Hanzi table with a fixed header and scrolling rows.
/// Set [trailingHeader] to add a narrow last column (e.g. "Result").
/// Needs a bounded height: put it in an Expanded or give [maxHeight].
class CardTable extends StatelessWidget {
  const CardTable({
    super.key,
    required this.rows,
    this.trailingHeader,
    this.maxHeight,
    this.radius = AppRadius.cardSmall,
    this.emptyText,
  });

  final List<CardRow> rows;
  final String? trailingHeader, emptyText;
  final double? maxHeight;
  final double radius;

  bool get _hasTrailing => trailingHeader != null;

  Map<int, TableColumnWidth> get _widths => {
        0: const FlexColumnWidth(1.25),
        1: const FlexColumnWidth(1),
        2: const FlexColumnWidth(0.8),
        if (_hasTrailing) 3: const FixedColumnWidth(52),
      };

  Widget _pad(int i, int n, Widget child, double v) => Padding(
        padding: EdgeInsets.fromLTRB(
            i == 0 ? AppSpace.s14 : 0, v, i == n - 1 ? AppSpace.s14 : 6, v),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final n = _hasTrailing ? 4 : 3;

    final header = Table(
      columnWidths: _widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppColors.tableHeader),
          children: [
            for (final (i, h) in [
              'German',
              'Pinyin',
              'Hanzi',
              if (_hasTrailing) trailingHeader!,
            ].indexed)
              _pad(
                  i,
                  n,
                  Text(h.toUpperCase(),
                      textAlign: i == 3 ? TextAlign.center : TextAlign.start,
                      style: AppText.tableHeader),
                  10),
          ],
        ),
      ],
    );

    final body = Table(
      columnWidths: _widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.rowDivider)),
      children: [
        for (final r in rows)
          TableRow(
            decoration: BoxDecoration(color: r.tint),
            children: [
              _pad(0, n, Text(r.german, style: AppText.cell), 10),
              _pad(
                  1,
                  n,
                  Text(r.pinyin,
                      style: AppText.body.copyWith(color: AppColors.textSecondary)),
                  10),
              _pad(2, n, HanziText(r.hanzi), 10),
              if (_hasTrailing)
                _pad(3, n, Center(child: r.trailing ?? const SizedBox.shrink()), 10),
            ],
          ),
      ],
    );

    Widget table = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (rows.isEmpty && emptyText != null)
          EmptyHint(emptyText!)
        else
          Flexible(child: SingleChildScrollView(child: body)),
      ],
    );
    if (maxHeight != null) {
      table = ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight!), child: table);
    }
    return SurfaceCard(radius: radius, child: table);
  }
}

/// One of a row of equal buttons of which the selected one is filled.
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? AppColors.primary : AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            side: BorderSide(
                color: selected ? AppColors.primary : AppColors.inputBorder,
                width: 1.5),
          ),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: AppSize.touch,
              child: Center(
                child: Text(label,
                    style: AppText.button.copyWith(
                        fontSize: 15,
                        color: selected ? Colors.white : AppColors.text)),
              ),
            ),
          ),
        ),
      );
}
