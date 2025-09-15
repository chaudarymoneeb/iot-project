class DeviceModel {
  final String id;
  final String name;
  final String type;
  bool isOn;
  final double power;
  final double voltage;
  final double current;
  final double currentLeakage;
  final double voltageLeakage;
  final double energy;

  DeviceModel({
    required this.id,
    required this.name,
    required this.type,
    required this.isOn,
    required this.power,
    required this.voltage,
    required this.current,
    required this.currentLeakage,
    required this.voltageLeakage,
    required this.energy,
  });

  // Convert object to Map for Firebase
  Map<String, dynamic> toMap() => {
    "id": id,
    "name": name,
    "type": type,
    "isOn": isOn,
    "power": power,
    "voltage": voltage,
    "current": current,
    "currentLeakage": currentLeakage,
    "voltageLeakage": voltageLeakage,
    "energy": energy,
  };

  // Create DeviceModel from Firebase Map
  factory DeviceModel.fromMap(Map<dynamic, dynamic> map, String id) {
    return DeviceModel(
      id: id,
      name: map["name"]?.toString() ?? "",
      type: map["type"]?.toString() ?? "",
      isOn: map["isOn"] ?? false,
      power: double.tryParse(map["power"]?.toString() ?? "0") ?? 0,
      voltage: double.tryParse(map["voltage"]?.toString() ?? "0") ?? 0,
      current: double.tryParse(map["current"]?.toString() ?? "0") ?? 0,
      currentLeakage:
          double.tryParse(map["currentLeakage"]?.toString() ?? "0") ?? 0,
      voltageLeakage:
          double.tryParse(map["voltageLeakage"]?.toString() ?? "0") ?? 0,
      energy: double.tryParse(map["energy"]?.toString() ?? "0") ?? 0,
    );
  }
}
