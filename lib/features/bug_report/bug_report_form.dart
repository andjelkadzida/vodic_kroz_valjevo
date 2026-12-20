import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

// Greys used only by the bug report form, checked for contrast in light and dark mode by the accessibility tests.
const _fieldBorder = Color(0xFF637084);
const _readOnlyFillLight = Color(0xFFF2F4F7);
const _readOnlyFillDark = Color(0xFF2A2F36);
const _hintLight = Color(0xFF344054);
const _hintDark = Color(0xFFB3BDC7);
const _sectionBorderLight = Color(0xFFD4DCE4);
const _sectionBorderDark = Color(0xFF4A5663);

/// The page background in light mode. Dark mode uses `darkScaffoldColor`.
const bugReportBackgroundLight = Color(0xFFF4F6F8);

/// The form's accent colour, adjusted so it stays readable in dark mode.
Color bugReportAccent(BuildContext context) =>
    adaptiveAccentColor(context, AppColors.navy);

/// The style of every text field in the form. Read-only fields, which show detected device details, get a grey fill so they don't look editable.
InputDecoration bugReportInputDecoration(
  BuildContext context, {
  String? hintText,
  bool readOnly = false,
}) {
  final dark = isDarkInterface(context);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: _fieldBorder),
  );
  return InputDecoration(
    filled: true,
    fillColor: readOnly
        ? (dark ? _readOnlyFillDark : _readOnlyFillLight)
        : surfaceColor(context),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: bugReportAccent(context), width: 2),
    ),
    hintText: hintText,
    hintStyle: Theme.of(context).textTheme.bodyLarge
        ?.copyWith(color: dark ? _hintDark : _hintLight),
  );
}

/// A field with a visible label above it.
/// Screen readers hear [semanticsLabel] on the field itself, and not the visible label as well, so the label is read once.
class BugReportLabeledField extends StatelessWidget {
  const BugReportLabeledField({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.child,
  });

  final String label;
  final String semanticsLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(label: semanticsLabel, child: child),
      ],
    );
  }
}

/// A card for one part of the form, with an icon and a heading that screen readers announce as a header.
class BugReportSection extends StatelessWidget {
  const BugReportSection({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final accent = bugReportAccent(context);
    return Card(
      margin: EdgeInsets.zero,
      color: surfaceColor(context),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDarkInterface(context)
              ? _sectionBorderDark
              : _sectionBorderLight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Icon(icon, color: accent)),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
