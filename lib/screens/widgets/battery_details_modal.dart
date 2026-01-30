import 'package:flutter/material.dart';
import '../../services/battery_service.dart';
import 'package:provider/provider.dart';

class BatteryDetailsModal extends StatelessWidget {
  const BatteryDetailsModal({super.key});

  @override
  Widget build(BuildContext context) {
    final batteryService = context.watch<BatteryService>();
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    return Container(
      decoration: BoxDecoration(
        color: darkPurple,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getBatteryIcon(batteryService.batteryLevel),
                  color: pureWhite,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Text(
                  'Battery Status',
                  style: TextStyle(
                    color: pureWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildInfoRow(
              'Current Charge',
              '${batteryService.batteryLevel}%',
              pureWhite,
              pureWhite,
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Status',
              batteryService.batteryStatusText,
              pureWhite,
              mutedGray,
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Charging',
              batteryService.isCharging ? 'Yes' : 'No',
              pureWhite,
              mutedGray,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: deepBlack.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: mutedGray, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Battery level affects save stability',
                      style: TextStyle(color: mutedGray, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pureWhite,
                  foregroundColor: deepBlack,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    Color labelColor,
    Color valueColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor, fontSize: 16)),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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
