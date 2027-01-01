import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

IconData giftIconFor(String name) => switch (name.toLowerCase()) {
  'mushaf' => Icons.menu_book_outlined,
  'certificate' => Icons.workspace_premium_outlined,
  'book' => Icons.auto_stories_outlined,
  'prayer mat' => Icons.texture_rounded,
  'voucher' => Icons.confirmation_number_outlined,
  _ => Icons.redeem_rounded,
};

/// Gold tinted tile with the gift's icon.
class GiftIcon extends StatelessWidget {
  const GiftIcon({super.key, required this.name, this.size = 48});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.goldContainer,
        borderRadius: BorderRadius.circular(
          size >= 44 ? AppSpacing.radius : AppSpacing.inputRadius,
        ),
      ),
      child: Icon(giftIconFor(name), color: tokens.onGoldContainer, size: 24),
    );
  }
}
