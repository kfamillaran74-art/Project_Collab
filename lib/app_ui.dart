import 'package:material_ui/material_ui.dart';

class TripCircleColors {
  static const ink = Color(0xFF192642);
  static const blue = Color(0xFF546CEB);
  static const background = Color(0xFFF8F9FD);
  static const secondaryText = Color(0xFF68748D);
}

class TripCircleButton extends StatelessWidget {
  const TripCircleButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 58,
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: TripCircleColors.blue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          if (icon != null) ...[const SizedBox(width: 12), Icon(icon)],
        ],
      ),
    ),
  );
}
