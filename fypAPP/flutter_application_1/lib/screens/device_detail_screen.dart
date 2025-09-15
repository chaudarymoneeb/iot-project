// ignore_for_file: unnecessary_cast

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/device_model.dart';
import 'package:go_router/go_router.dart';

class DeviceDetailScreen extends StatefulWidget {
  final DeviceModel device;

  const DeviceDetailScreen({super.key, required this.device});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  late DeviceModel device;
  late DatabaseReference _deviceRef;

  @override
  void initState() {
    super.initState();
    device = widget.device;

    // Firebase Realtime Database reference
    _deviceRef = FirebaseDatabase.instance.ref(
      "appliances/${widget.device.id}",
    );

    // Listen for real-time changes safely
    _deviceRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(
          data as Map<dynamic, dynamic>,
        );
        setState(() {
          device = DeviceModel(
            id: widget.device.id,
            name: map['name']?.toString() ?? widget.device.name,
            type: map['type']?.toString() ?? widget.device.type,
            isOn: map['isOn'] == true,
            voltage: double.tryParse(map['voltage']?.toString() ?? "0") ?? 0,
            current: double.tryParse(map['current']?.toString() ?? "0") ?? 0,
            power: double.tryParse(map['power']?.toString() ?? "0") ?? 0,
            energy: double.tryParse(map['energy']?.toString() ?? "0") ?? 0,
            currentLeakage:
                double.tryParse(map['currentLeakage']?.toString() ?? "0") ?? 0,
            voltageLeakage:
                double.tryParse(map['voltageLeakage']?.toString() ?? "0") ?? 0,
          );
        });
      }
    });
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.7), Colors.black.withOpacity(0.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.7),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        context.pop();
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0f2027),
        appBar: AppBar(
          title: Text(device.name),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            children: [
              _buildStatCard(
                "Voltage",
                "${device.voltage.toStringAsFixed(2)} V",
                Colors.blue,
                Icons.flash_on,
              ),
              _buildStatCard(
                "Current",
                "${device.current.toStringAsFixed(2)} A",
                Colors.orange,
                Icons.bolt,
              ),
              _buildStatCard(
                "Power",
                "${device.power.toStringAsFixed(2)} W",
                Colors.green,
                Icons.power,
              ),
              _buildStatCard(
                "Energy",
                "${device.energy.toStringAsFixed(2)} kWh",
                Colors.purple,
                Icons.energy_savings_leaf,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
