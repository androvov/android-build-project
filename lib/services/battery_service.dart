import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:battery_plus/battery_plus.dart';

class BatteryService extends ChangeNotifier {
  final Battery _battery = Battery();
  int _batteryLevel = 100;
  BatteryState _batteryState = BatteryState.full;
  Timer? _pollTimer;

  int get batteryLevel => _batteryLevel;
  BatteryState get batteryState => _batteryState;

  bool get isNormalBattery => _batteryLevel >= 30;
  bool get isLowBattery => _batteryLevel < 30 && _batteryLevel >= 15;
  bool get isCriticalBattery => _batteryLevel < 15;

  bool get isCharging =>
      _batteryState == BatteryState.charging ||
      _batteryState == BatteryState.full;

  String get batteryStatusText {
    if (_batteryState == BatteryState.charging) {
      return 'Charging';
    } else if (_batteryState == BatteryState.full) {
      return 'Fully charged';
    } else {
      return 'Not charging';
    }
  }

  Future<void> init() async {
    try {
      _batteryLevel = await _battery.batteryLevel;
      _batteryState = await _battery.batteryState;

      // Listen to battery state changes
      _battery.onBatteryStateChanged.listen((state) {
        _batteryState = state;
        notifyListeners();
      });

      // Poll battery level periodically (every 60 seconds)
      _pollTimer = Timer.periodic(const Duration(seconds: 60), (_) async {
        try {
          final level = await _battery.batteryLevel;
          if (level != _batteryLevel) {
            _batteryLevel = level;
            notifyListeners();
          }
        } catch (e) {
          print('Error polling battery level: $e');
        }
      });

      // Use addPostFrameCallback to avoid calling notifyListeners during build
      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    } catch (e) {
      print('Error initializing battery service: $e');
      // Set safe defaults
      _batteryLevel = 100;
      _batteryState = BatteryState.full;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
