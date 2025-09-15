// ignore_for_file: deprecated_member_use, unnecessary_import

import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/device_model.dart';

class OverviewTab extends StatelessWidget {
  final List<DeviceModel> appliances;
  final void Function(DeviceModel) onDeviceTap;

  const OverviewTab({
    super.key,
    required this.appliances,
    required this.onDeviceTap,
  });

  @override
  Widget build(BuildContext context) {
    if (appliances.isEmpty) {
      return const Center(
        child: Text(
          "No devices found",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFe0e0e0), Color(0xFFf5f5f5), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appliances.length,
        itemBuilder: (context, index) {
          final device = appliances[index];

          return _HoverTile(
            device: device,
            onTap: () => onDeviceTap(device),
            getIcon: _getIcon,
          );
        },
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
      case "fan":
        return Icons.toys;
      case "bulb":
        return Icons.lightbulb_outline;
      case "pump":
        return Icons.water_drop;
      case "bell":
        return Icons.notifications_active;
      case "door":
        return Icons.sensor_door;
      case "window":
        return Icons.window;
      default:
        return Icons.devices_other;
    }
  }
}

class _HoverTile extends StatefulWidget {
  final DeviceModel device;
  final VoidCallback onTap;
  final IconData Function(String type) getIcon;

  const _HoverTile({
    required this.device,
    required this.onTap,
    required this.getIcon,
  });

  @override
  State<_HoverTile> createState() => _HoverTileState();
}

class _HoverTileState extends State<_HoverTile> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final device = widget.device;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: _isHovering
                  ? [
                      Colors.yellow.shade100.withOpacity(0.5),
                      Colors.yellow.shade50.withOpacity(0.3),
                    ]
                  : [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: _isHovering
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
            border: Border.all(
              color: _isHovering ? Colors.black87 : Colors.white24,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                widget.getIcon(device.type),
                size: 40,
                color: _isHovering
                    ? Colors.black87
                    : (device.isOn ? Colors.black : Colors.grey.shade600),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name.isNotEmpty ? device.name : "Unnamed",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: _isHovering ? Colors.black87 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      device.isOn ? "Active" : "Inactive",
                      style: TextStyle(
                        color: _isHovering
                            ? Colors.black87
                            : (device.isOn
                                  ? Colors.black
                                  : Colors.grey.shade600),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _isHovering
                      ? Colors.black.withOpacity(0.1)
                      : device.isOn
                      ? Colors.yellow.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  device.isOn ? "ON" : "OFF",
                  style: TextStyle(
                    color: _isHovering
                        ? Colors.black87
                        : (device.isOn ? Colors.black87 : Colors.grey.shade700),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
