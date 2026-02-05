import 'package:flutter/material.dart';

/// TileWidget displays a single tile with its value and appropriate styling
class TileWidget extends StatelessWidget {
  final int value;

  const TileWidget({
    super.key,
    required this.value,
  });

  /// Returns the background color based on tile value
  Color _getBackgroundColor() {
    switch (value) {
      case 0:
        return const Color(0xFFCDC1B4);
      case 2:
        return const Color(0xFFEEE4DA);
      case 4:
        return const Color(0xFFEDE0C8);
      case 8:
        return const Color(0xFFF2B179);
      case 16:
        return const Color(0xFFF59563);
      case 32:
        return const Color(0xFFF67C5F);
      case 64:
        return const Color(0xFFF65E3B);
      case 128:
        return const Color(0xFFEDCF72);
      case 256:
        return const Color(0xFFEDCC61);
      case 512:
        return const Color(0xFFEDC850);
      case 1024:
        return const Color(0xFFEDC53F);
      case 2048:
        return const Color(0xFFEDC22E);
      default:
        return const Color(0xFF3C3A32);
    }
  }

  /// Returns the text color based on tile value
  Color _getTextColor(bool isDark) {
    if (isDark) {
      return Colors.black;
    }
    if (value <= 4) {
      return const Color(0xFF776E65);
    }
    return Colors.white;
  }

  /// Returns the font size based on tile value
  double _getFontSize() {
    if (value < 100) {
      return 32;
    } else if (value < 1000) {
      return 28;
    } else {
      return 24;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: value == 0
            ? const SizedBox()
            : Text(
                value.toString(),
                style: TextStyle(
                  fontSize: _getFontSize(),
                  fontWeight: FontWeight.bold,
                  color: _getTextColor(isDark),
                ),
              ),
      ),
    );
  }
}
