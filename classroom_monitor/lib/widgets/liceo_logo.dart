import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/liceo_info.dart';
import '../constants/theme.dart';

enum LiceoLogoSize { small, medium, large }

class LiceoLogo extends StatelessWidget {
  const LiceoLogo({super.key, this.size = LiceoLogoSize.medium});

  final LiceoLogoSize size;

  static Future<Uint8List> loadAssetBytes() async {
    final data = await rootBundle.load(logoPath);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  double get _diameter => switch (size) {
        LiceoLogoSize.small => 38,
        LiceoLogoSize.medium => 62,
        LiceoLogoSize.large => 104,
      };

  @override
  Widget build(BuildContext context) {
    final diameter = _diameter;
    return Container(
      width: diameter,
      height: diameter,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        logoPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _fallback(diameter),
      ),
    );
  }

  Widget _fallback(double diameter) => Center(
        child: Text(
          universityShortName,
          style: TextStyle(
            color: AppColors.brand,
            fontSize: diameter * 0.22,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
          ),
        ),
      );
}
