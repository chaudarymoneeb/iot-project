import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:go_router/go_router.dart';
import '../models/device_model.dart';
import '../widgets/overview_tab.dart';
import '../widgets/control_tab.dart';
import '../widgets/energy_tab.dart';
import '../widgets/security_tab.dart';
import '../widgets/logs_tab.dart';
import '../widgets/voice_tab.dart'; // ✅ VoiceTab import

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("appliances");
  final DatabaseReference _byTypeRef = FirebaseDatabase.instance.ref(
    "appliances_by_type",
  );

  List<DeviceModel> appliancesList = [];

  @override
  void initState() {
    super.initState();
    _listenToRealtimeDB();
  }

  void _listenToRealtimeDB() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        final List<DeviceModel> updatedList = [];
        data.forEach((key, value) {
          if (value is Map &&
              value.containsKey("name") &&
              value.containsKey("type")) {
            updatedList.add(
              DeviceModel(
                id: key.toString(),
                name: (value['name'] ?? "").toString(),
                type: (value['type'] ?? "").toString(),
                isOn: (value['isOn'] ?? false) as bool,
                power: double.tryParse(value['power']?.toString() ?? "0") ?? 0,
                voltage:
                    double.tryParse(value['voltage']?.toString() ?? "0") ?? 0,
                current:
                    double.tryParse(value['current']?.toString() ?? "0") ?? 0,
                energy:
                    double.tryParse(value['energy']?.toString() ?? "0") ?? 0,
                currentLeakage:
                    double.tryParse(
                      value['currentLeakage']?.toString() ?? "0",
                    ) ??
                    0,
                voltageLeakage:
                    double.tryParse(
                      value['voltageLeakage']?.toString() ?? "0",
                    ) ??
                    0,
              ),
            );
          }
        });
        setState(() => appliancesList = updatedList);
      }
    });
  }

  void _toggleDevice(DeviceModel device) async {
    final updatedState = !device.isOn;
    await _dbRef.child(device.id).update({'isOn': updatedState});
    await _byTypeRef.child(device.type).update({'isOn': updatedState});

    setState(() {
      final index = appliancesList.indexWhere((d) => d.id == device.id);
      if (index != -1) appliancesList[index].isOn = updatedState;
    });

    final logsRef = FirebaseDatabase.instance.ref("logs");
    final now = DateTime.now()
        .toIso8601String()
        .replaceFirst("T", " ")
        .split('.')
        .first;
    final event =
        "${device.name} turned ${updatedState ? "ON" : "OFF"} (via app/voice)";
    logsRef.push().set({"time": now, "event": event});
  }

  void _signOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Sign Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      GoRouter.of(context).go('/login'); // Reset stack
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> _titles = [
      "Overview",
      "Control",
      "Energy Analytics",
      "Security",
      "Logs",
      "Voice Control", // ✅ New tab
      "Sign Out",
    ];

    final List<Widget> _tabs = [
      OverviewTab(
        appliances: appliancesList,
        onDeviceTap: (device) {
          GoRouter.of(context).push('/dashboard/device-detail', extra: device);
        },
      ),
      ControlTab(appliances: appliancesList, onToggle: _toggleDevice),
      EnergyTab(appliancesList: appliancesList),
      SecurityTab(),
      const LogsTab(),
      VoiceTab(
        appliances: appliancesList,
        onToggle: _toggleDevice,
      ), // ✅ VoiceTab
      const SizedBox.shrink(),
    ];

    final safeIndex = (_currentIndex >= 0 && _currentIndex < _titles.length)
        ? _currentIndex
        : 0;

    return WillPopScope(
      onWillPop: () async => false, // Disable back button
      child: Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: safeIndex,
              onDestinationSelected: (index) {
                if (index == _titles.length - 1) {
                  _signOut();
                } else {
                  setState(() => _currentIndex = index);
                }
              },
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard),
                  label: Text('Overview'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings),
                  label: Text('Control'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.show_chart),
                  label: Text('Energy'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.security),
                  label: Text('Security'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.history),
                  label: Text('Logs'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.mic),
                  label: Text('Voice Control'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.logout),
                  label: Text('Sign Out'),
                ),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: Column(
                children: [
                  AppBar(
                    title: Text(_titles[safeIndex]),
                    centerTitle: true,
                    automaticallyImplyLeading: false,
                    leading: null,
                  ),
                  Expanded(child: _tabs[safeIndex]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
