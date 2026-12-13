import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';

/// Quick question input bar that forwards a student's draft question to AI Study Tutor.
class AskAiBar extends StatefulWidget {
  const AskAiBar({super.key, required this.strings, required this.onSubmit});

  final AppStrings strings;
  final ValueChanged<String> onSubmit;

  @override
  State<AskAiBar> createState() => _AskAiBarState();
}

class _AskAiBarState extends State<AskAiBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    widget.onSubmit(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 460;
        final textField = TextField(
          controller: _controller,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _handleSubmit(),
          decoration: InputDecoration(
            hintText: widget.strings.askAiHint,
            prefixIcon: const Icon(Icons.search_rounded),
          ),
        );

        final submitButton = FilledButton.icon(
          onPressed: _handleSubmit,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(widget.strings.askAiButton),
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [textField, const SizedBox(height: 10), submitButton],
          );
        }

        return Row(
          children: [
            Expanded(child: textField),
            const SizedBox(width: 12),
            submitButton,
          ],
        );
      },
    );
  }
}
