import 'package:material_ui/material_ui.dart';

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? trailing;

  const InfoRow({super.key, required this.icon, required this.text, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
