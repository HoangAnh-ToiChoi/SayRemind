import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

// Độ nhạy của từng vạch, vạch giữa cao nhất
const _weights = [0.4, 0.7, 1.0, 0.7, 0.4];

/// Sóng âm đơn giản: vạch cao theo độ to của tiếng, im thì đứng yên.
class SoundWave extends StatelessWidget {
  const SoundWave({super.key, required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    final duration = AppSizes.motion(context, AppSizes.motionFast);
    const room = AppSizes.waveHeight - AppSizes.waveBarWidth;
    return ExcludeSemantics(
      child: SizedBox(
        height: AppSizes.waveHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSizes.s8,
          children: [
            for (final weight in _weights)
              AnimatedContainer(
                duration: duration,
                width: AppSizes.waveBarWidth,
                height: AppSizes.waveBarWidth + room * weight * level,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(AppSizes.rPill),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
