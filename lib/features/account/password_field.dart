import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.showLabel,
    required this.hideLabel,
    this.autofillHints,
    this.toggleKey,
  });

  final TextEditingController controller;
  final String label;
  final String showLabel;
  final String hideLabel;
  final Iterable<String>? autofillHints;
  final Key? toggleKey;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final tooltip = _visible ? widget.hideLabel : widget.showLabel;
    return TextField(
      controller: widget.controller,
      obscureText: !_visible,
      autofillHints: widget.autofillHints,
      keyboardType: TextInputType.visiblePassword,
      decoration: InputDecoration(
        labelText: widget.label,
        filled: true,
        fillColor: ElpisColors.paper,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        contentPadding: const EdgeInsets.fromLTRB(16, 18, 8, 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        suffixIcon: Semantics(
          button: true,
          label: tooltip,
          child: IconButton(
            key: widget.toggleKey,
            tooltip: tooltip,
            onPressed: () => setState(() => _visible = !_visible),
            icon: Icon(
              _visible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: ElpisColors.sage,
            ),
          ),
        ),
      ),
    );
  }
}
