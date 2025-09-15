import '../models/device_model.dart';
import 'dart:math';

class DeviceService {
  static List<DeviceModel> getDevices() {
    return List.generate(6, (index) {
      return DeviceModel(
        id: index.toString(),
        name: 'Device ${index + 1}',
        type: 'Bulb',
        isOn: Random().nextBool(),
        power: Random().nextDouble() * 100,
        voltage: Random().nextDouble() * 240,
        current: Random().nextDouble() * 5,
        currentLeakage: Random().nextDouble(), // Added
        voltageLeakage: Random().nextDouble(),
        energy: 0.0, // Added
      );
    });
  }

  static DeviceModel getDeviceById(String id) {
    return getDevices().firstWhere((device) => device.id == id);
  }
}
