import 'package:flutter/material.dart';

/// Filled button that is disabled and shows a spinner while [isLoading].
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
        : Text(label);
    final onTap = isLoading ? null : onPressed;
    if (icon != null && !isLoading) {
      return FilledButton.icon(onPressed: onTap, icon: Icon(icon), label: child);
    }
    return FilledButton(onPressed: onTap, child: child);
  }
}
