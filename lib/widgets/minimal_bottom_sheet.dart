import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Opens a unified monochrome editorial bottom sheet with consistent
/// rounded corners, safe-area handling, and backdrop scrim.
Future<T?> showMinimalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: builder,
  );
}

/// Shared 3-zone bottom sheet shell:
/// 1. Pinned drag handle + header (optional leading, title, optional action, close `✕`)
/// 2. Scrollable body
/// 3. Optional pinned footer CTA bar
class MinimalBottomSheetShell extends StatelessWidget {
  final String title;
  final Widget? leading;
  final Widget? headerAction;
  final String closeLabel;
  final Widget body;
  final Widget? footer;
  final EdgeInsetsGeometry bodyPadding;
  final double maxHeightFactor;

  const MinimalBottomSheetShell({
    super.key,
    required this.title,
    this.leading,
    this.headerAction,
    required this.closeLabel,
    required this.body,
    this.footer,
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 12, 20, 16),
    this.maxHeightFactor = 0.85,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final softLine = theme.colorScheme.outline.withValues(
      alpha: isDark ? 0.45 : 0.55,
    );
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * maxHeightFactor,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Zone 1 — Pinned Drag Handle & Header
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  if (headerAction != null) ...[
                    headerAction!,
                    const SizedBox(width: 6),
                  ],
                  Semantics(
                    button: true,
                    label: closeLabel,
                    child: Material(
                      color: theme.colorScheme.surfaceContainerHighest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 0.75, color: softLine),

            // Zone 2 — Scrollable Body
            Flexible(
              child: SingleChildScrollView(
                padding: bodyPadding,
                child: body,
              ),
            ),

            // Zone 3 — Optional Pinned Footer
            if (footer != null)
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: softLine, width: 0.75),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottomInset),
                child: footer!,
              )
            else if (bottomInset > 0)
              SizedBox(height: bottomInset),
          ],
        ),
      ),
    );
  }
}
