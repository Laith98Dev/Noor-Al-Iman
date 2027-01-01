import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import 'initials_avatar.dart';

/// List row: 40 avatar, bold name, one muted line, optional trailing widget.
class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.initials,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String initials;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            10,
            AppSpacing.sm,
            10,
          ),
          child: Row(
            children: [
              InitialsAvatar(initials: initials),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ?trailing,
              if (trailing == null && onTap != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: Icon(Icons.chevron_right_rounded, color: muted),
                ),
              if (trailing != null) const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
