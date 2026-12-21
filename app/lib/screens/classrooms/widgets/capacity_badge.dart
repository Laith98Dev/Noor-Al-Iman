import 'package:material_ui/material_ui.dart';

import '../../../core/constants/classroom_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/classroom.dart';

bool _isFull(Classroom c) => c.isFull || c.enrolledCount >= c.maxSize;

class CapacityBadge extends StatelessWidget {
  const CapacityBadge({super.key, required this.classroom});

  final Classroom classroom;

  @override
  Widget build(BuildContext context) {
    final full = _isFull(classroom);
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return Container(
      height: 24,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      alignment: AlignmentDirectional.center,
      decoration: ShapeDecoration(
        color: full ? tokens.errorContainer : scheme.primaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Text(
        full
            ? ClassroomStrings.fullBadge(
                classroom.enrolledCount,
                classroom.maxSize,
              )
            : '${classroom.enrolledCount}/${classroom.maxSize}',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: full ? tokens.error : scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class CapacityBar extends StatelessWidget {
  const CapacityBar({super.key, required this.classroom});

  final Classroom classroom;

  @override
  Widget build(BuildContext context) {
    final value = classroom.maxSize == 0
        ? 0.0
        : (classroom.enrolledCount / classroom.maxSize).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 8,
        color: _isFull(classroom) ? context.tokens.error : null,
      ),
    );
  }
}
