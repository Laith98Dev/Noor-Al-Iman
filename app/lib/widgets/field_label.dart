import 'package:material_ui/material_ui.dart';

/// Field label. A trailing " *" is drawn in the error colour, as in the design.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    if (!text.endsWith(' *')) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        text: text.substring(0, text.length - 2),
        style: style,
        children: [
          TextSpan(
            text: ' *',
            style: style?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ),
    );
  }
}
