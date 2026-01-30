import 'package:flutter/material.dart';
import '../../services/battery_service.dart';
import 'package:provider/provider.dart';
import 'battery_details_modal.dart';

class BatteryIndicator extends StatelessWidget {
  const BatteryIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final batteryService = context.watch<BatteryService>();
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final freshGreen = const Color(0xFF6FCF97);

    Color getBatteryColor() {
      if (batteryService.isCriticalBattery) {
        return freshGreen;
      } else if (batteryService.isLowBattery) {
        return goldenYellow;
      }
      return pureWhite;
    }

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => const BatteryDetailsModal(),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getBatteryIcon(batteryService.batteryLevel),
              color: getBatteryColor(),
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              '${batteryService.batteryLevel}%',
              style: TextStyle(
                color: getBatteryColor(),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (batteryService.isCriticalBattery)
              Container(
                margin: const EdgeInsets.only(left: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: freshGreen,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getBatteryIcon(int level) {
    if (level >= 90) return Icons.battery_full;
    if (level >= 70) return Icons.battery_5_bar;
    if (level >= 50) return Icons.battery_4_bar;
    if (level >= 30) return Icons.battery_3_bar;
    if (level >= 15) return Icons.battery_2_bar;
    return Icons.battery_1_bar;
  }
}
