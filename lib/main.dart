import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ble/universal_ble.dart';

const String airBridgeServiceUuid = 'a1b2c3d4-1234-5678-9abc-def012345678';

const String airBridgeDeviceInfoUuid = 'a1b2c3d4-1234-5678-9abc-def012345679';
void main() {
  runApp(const AirBridgeApp());
}

class AirBridgeApp extends StatelessWidget {
  const AirBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AirBridge',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0D12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C7CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

enum AirBridgeMode { idle, send, receive }

class _DashboardState extends State<Dashboard> {
  AirBridgeMode _mode = AirBridgeMode.idle;

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF252B3A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 760;

          return Row(
            children: [
              if (desktop) const Sidebar(),
              Expanded(
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: desktop ? 45 : 22,
                      vertical: 28,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!desktop) const BrandHeader(),

                            const SizedBox(height: 30),

                            const Text(
                              'Share without limits.',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1,
                              ),
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Transfer files directly between your devices.',
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF9299AA),
                              ),
                            ),

                            const SizedBox(height: 35),

                            Row(
                              children: [
                                Expanded(
                                  child: ActionCard(
                                    icon: Icons.upload_rounded,
                                    title: 'Send files',
                                    description:
                                        'Share files with nearby devices.',
                                    color: const Color(0xFF7185FF),
                                    onTap: () => setState(() {
                                      _mode = AirBridgeMode.send;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ActionCard(
                                    icon: Icons.download_rounded,
                                    title: 'Receive files',
                                    description:
                                        'Accept incoming file transfers.',
                                    color: const Color(0xFF35C9A0),
                                    onTap: () => setState(() {
                                      _mode = AirBridgeMode.receive;
                                    }),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 38),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Nearby devices',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'BLUETOOTH LE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.4,
                                    color: Color(0xFF9299AA),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            if (_mode != AirBridgeMode.idle) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _mode == AirBridgeMode.send
                                          ? 'SEND MODE'
                                          : 'RECEIVE MODE',
                                      style: const TextStyle(
                                        color: Color(0xFF8997FF),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _mode = AirBridgeMode.idle;
                                    }),
                                    child: const Text('Exit mode'),
                                  ),
                                ],
                              ),
                            ],
                            DeviceAdvertiserPanel(
                              enabled: _mode == AirBridgeMode.receive,
                            ),
                            if (_mode == AirBridgeMode.send)
                              const DevicePanel(enabled: true)
                            else if (_mode == AirBridgeMode.receive)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Text(
                                  'Your device is discoverable. Keep AirBridge open while waiting for a sender.',
                                  style: TextStyle(
                                    color: Color(0xFF9299AA),
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            else
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'Choose Send files or Receive files to discover nearby devices.',
                                  style: TextStyle(
                                    color: Color(0xFF9299AA),
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 25),

                            PairingCard(
                              onTap: () => showMessage(
                                context,
                                'QR pairing will be implemented soon.',
                              ),
                            ),

                            const SizedBox(height: 35),

                            const Center(
                              child: Text(
                                'AIRBRIDGE  •  OFFLINE FILE SHARING',
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 2,
                                  color: Color(0xFF62697A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.swap_horiz_rounded,
          size: 30,
          color: Color(0xFF8290FF),
        ),
        const SizedBox(width: 8),
        const Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'AirBridge',
              maxLines: 1,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 235,
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Color(0xFF11141C),
        border: Border(right: BorderSide(color: Color(0xFF252A36))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandHeader(),
          const SizedBox(height: 55),
          const SidebarItem(
            icon: Icons.dashboard_rounded,
            title: 'Dashboard',
            selected: true,
          ),
          const SidebarItem(
            icon: Icons.history_rounded,
            title: 'Transfer history',
          ),
          const SidebarItem(icon: Icons.devices_rounded, title: 'My devices'),
          const Spacer(),
          const SidebarItem(icon: Icons.settings_rounded, title: 'Settings'),
          const SizedBox(height: 15),
          const Text(
            'VERSION 0.1.0',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF62697A),
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.title,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF252D4C) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: selected ? const Color(0xFF8997FF) : const Color(0xFF858C9B),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : const Color(0xFF9299AA),
          ),
        ),
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF151923),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF292F3C)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 27),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9299AA),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeviceAdvertiserPanel extends StatefulWidget {
  final bool enabled;

  const DeviceAdvertiserPanel({super.key, required this.enabled});

  @override
  State<DeviceAdvertiserPanel> createState() => _DeviceAdvertiserPanelState();
}

class _DeviceAdvertiserPanelState extends State<DeviceAdvertiserPanel> {
  String _status = 'Starting AirBridge advertising...';
  bool _isAdvertising = false;

  @override
  void initState() {
    super.initState();

    final isSupportedPlatform =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.android);

    if (!isSupportedPlatform) {
      _status = 'BLE advertising is not enabled on this platform';
    } else if (widget.enabled) {
      _startAdvertising();
    } else {
      _status =
          'Advertising is off. Select Receive files to become discoverable.';
    }
  }

  @override
  void didUpdateWidget(covariant DeviceAdvertiserPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) {
      _startAdvertising();
    } else if (!widget.enabled && oldWidget.enabled) {
      _stopAdvertising();
    }
  }

  Future<void> _stopAdvertising() async {
    try {
      await UniversalBlePeripheral.stopAdvertising();
      await UniversalBlePeripheral.clearServices();
    } catch (_) {
      // The peripheral may already be stopped.
    }
    if (!mounted) return;
    setState(() {
      _isAdvertising = false;
      _status = 'Advertising is off.';
    });
  }

  Future<void> _startAdvertising() async {
    try {
      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      final isWindows = defaultTargetPlatform == TargetPlatform.windows;

      if (isAndroid) {
        // Android 12+ requires the runtime Bluetooth permissions, including
        // BLUETOOTH_ADVERTISE, before peripheral advertising can begin.
        await UniversalBle.requestPermissions(withAndroidFineLocation: false);
      }

      final capabilities = await UniversalBlePeripheral.getCapabilities();

      if (!capabilities.supportsPeripheralMode) {
        throw Exception('This device does not support BLE peripheral mode.');
      }

      final readiness = await UniversalBlePeripheral.getAvailabilityState();

      if (readiness != PeripheralReadinessState.ready) {
        throw Exception('Bluetooth is not ready: $readiness');
      }

      // Both platforms expose the same AirBridge GATT identity characteristic.
      final deviceLabel = isWindows ? 'Windows PC' : 'Android phone';
      final deviceInfoValue = Uint8List.fromList(
        utf8.encode('AirBridge|$deviceLabel|1.0'),
      );

      UniversalBlePeripheral.setReadRequestHandlers((
        deviceId,
        characteristicId,
        offset,
        value,
      ) {
        if (characteristicId.toLowerCase() == airBridgeDeviceInfoUuid) {
          return PeripheralReadRequestResult(value: deviceInfoValue);
        }
        return null;
      });

      await UniversalBlePeripheral.addService(
        BlePeripheralService(
          uuid: airBridgeServiceUuid,
          primary: true,
          characteristics: [
            BlePeripheralCharacteristic(
              uuid: airBridgeDeviceInfoUuid,
              properties: [CharacteristicProperty.read],
              permissions: [PeripheralAttributePermission.readable],
            ),
          ],
        ),
      );

      await UniversalBlePeripheral.startAdvertising(
        services: [airBridgeServiceUuid],
      );

      if (!mounted) return;

      setState(() {
        _isAdvertising = true;
        _status = isWindows
            ? 'AirBridge is discoverable (Windows)'
            : 'AirBridge is discoverable (Android)';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _status = 'Advertising failed: $e';
      });
    }
  }

  @override
  void dispose() {
    if (_isAdvertising) {
      unawaited(UniversalBlePeripheral.stopAdvertising());
      unawaited(UniversalBlePeripheral.clearServices());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.windows &&
            defaultTargetPlatform != TargetPlatform.android)) {
      return const SizedBox.shrink();
    }

    return ListTile(
      leading: Icon(
        _isAdvertising ? Icons.bluetooth_connected : Icons.bluetooth,
      ),
      title: const Text('AirBridge Bluetooth'),
      subtitle: Text(_status),
    );
  }
}

class DevicePanel extends StatefulWidget {
  final bool enabled;

  const DevicePanel({super.key, required this.enabled});

  @override
  State<DevicePanel> createState() => _DevicePanelState();
}

class _DevicePanelState extends State<DevicePanel> {
  StreamSubscription<BleDevice>? _scanSubscription;
  final List<BleDevice> _devices = [];
  final Map<String, String> _deviceNames = {};
  final Set<String> _identityReadAttempts = {};
  String? _connectingDeviceId;

  bool _isScanning = false;
  bool _isStarting = false;
  String _status = 'Ready to scan for nearby Bluetooth devices.';

  @override
  void initState() {
    super.initState();
    _scanSubscription = UniversalBle.scanStream.listen(
      _onDeviceFound,
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _status = 'Scan error: $error';
          _isScanning = false;
          _isStarting = false;
        });
      },
    );
    if (widget.enabled) {
      _startScanning();
    }
  }

  @override
  void didUpdateWidget(covariant DevicePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) {
      _startScanning();
    } else if (!widget.enabled && oldWidget.enabled) {
      _stopScanning();
    }
  }

  void _onDeviceFound(BleDevice device) {
    if (!mounted) return;

    // Only accept devices advertising the AirBridge service.
    final isAirBridge = device.services.any(
      (service) => service.toLowerCase() == airBridgeServiceUuid.toLowerCase(),
    );

    if (!isAirBridge) return;

    setState(() {
      final index = _devices.indexWhere(
        (item) => item.deviceId == device.deviceId,
      );

      if (index == -1) {
        _devices.add(device);
      } else {
        _devices[index] = device;
      }

      _devices.sort((a, b) => (b.rssi ?? -999).compareTo(a.rssi ?? -999));

      _status = '${_devices.length} AirBridge device(s) discovered.';
    });

    // Read the friendly name automatically on either platform as soon as an
    // AirBridge device is discovered. Only attempt once per scan session.
    if (!_identityReadAttempts.contains(device.deviceId) &&
        _deviceNames[device.deviceId] == null &&
        _connectingDeviceId == null) {
      _identityReadAttempts.add(device.deviceId);
      unawaited(_connectAndRead(device));
    }
  }

  Future<void> _connectAndRead(BleDevice device) async {
    if (_connectingDeviceId != null) return;

    setState(() {
      _connectingDeviceId = device.deviceId;
      _status = 'Connecting to ${device.name ?? 'AirBridge device'}...';
    });

    try {
      if (_isScanning) {
        await UniversalBle.stopScan();
        if (mounted) {
          setState(() => _isScanning = false);
        }
      }

      await device.connect();

      final services = await device.discoverServices();
      final hasAirBridgeService = services.any(
        (service) =>
            service.uuid.toLowerCase() == airBridgeServiceUuid.toLowerCase(),
      );
      if (!hasAirBridgeService) {
        throw Exception('AirBridge service was not found on this device.');
      }

      final characteristic = await device.getCharacteristic(
        airBridgeDeviceInfoUuid,
        service: airBridgeServiceUuid,
      );
      final bytes = await characteristic.read();
      final payload = utf8.decode(bytes, allowMalformed: true).trim();
      final parts = payload.split('|');

      if (parts.length >= 3 && parts[0] == 'AirBridge') {
        final friendlyName = parts[1].trim();
        if (friendlyName.isNotEmpty && mounted) {
          setState(() {
            _deviceNames[device.deviceId] = friendlyName;
            _status = 'Connected to $friendlyName (version ${parts[2]}).';
          });
        }
      } else {
        throw Exception('Unexpected device information: $payload');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _status = 'Connection failed: $error';
        });
      }
    } finally {
      // Identity reading is only a short BLE session. Always release the GATT
      // connection so the other device can advertise/connect again after a
      // Send/Receive mode swap.
      try {
        await device.disconnect();
      } catch (_) {
        // The connection may already have been closed or may never have
        // completed. Cleanup should not hide the original connection result.
      }

      if (mounted) {
        setState(() => _connectingDeviceId = null);
      }
    }
  }

  Future<void> _startScanning() async {
    if (!widget.enabled || _isScanning || _isStarting) return;

    setState(() {
      _isStarting = true;
      _status = 'Checking Bluetooth and permissions...';
      _devices.clear();
      _identityReadAttempts.clear();
    });

    try {
      await UniversalBle.requestPermissions(withAndroidFineLocation: false);

      final availability = await UniversalBle.getBluetoothAvailabilityState();

      if (availability != AvailabilityState.poweredOn) {
        if (!mounted) return;
        setState(() {
          _isStarting = false;
          _status =
              'Bluetooth is not ready: '
              '${availability.toString().split('.').last}. '
              'Turn on Bluetooth and try again.';
        });
        return;
      }

      await UniversalBle.startScan(
        scanFilter: ScanFilter(withServices: [airBridgeServiceUuid]),
        skipDuplicates: true,
      );
      if (!mounted) return;
      setState(() {
        _isStarting = false;
        _isScanning = true;
        _status = 'Scanning for nearby BLE devices...';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isStarting = false;
        _isScanning = false;
        _status = 'Could not start scanning: $error';
      });
    }
  }

  Future<void> _stopScanning() async {
    try {
      await UniversalBle.stopScan();
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _isStarting = false;
        _status = 'Scan stopped. ${_devices.length} device(s) found.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Could not stop scanning: $error';
      });
    }
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    if (_isScanning) {
      unawaited(UniversalBle.stopScan());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF151923),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF292F3C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bluetooth_searching_rounded,
                color: Color(0xFF8997FF),
                size: 25,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _status,
                  style: const TextStyle(
                    color: Color(0xFFB9C0D0),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: (!widget.enabled || _isScanning || _isStarting)
                      ? null
                      : _startScanning,
                  icon: _isStarting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search_rounded, size: 18),
                  label: Text(_isStarting ? 'Starting...' : 'Start scan'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isScanning ? _stopScanning : null,
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  label: const Text('Stop'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_devices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Column(
                children: [
                  Icon(
                    _isScanning
                        ? Icons.bluetooth_searching_rounded
                        : Icons.devices_other_rounded,
                    size: 38,
                    color: const Color(0xFF667085),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isScanning ? 'Searching...' : 'No devices found yet',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Nearby Bluetooth LE devices will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Color(0xFF9299AA)),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _devices.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: Color(0xFF292F3C)),
              itemBuilder: (context, index) {
                final device = _devices[index];
                final rawName = device.name?.trim();
                final displayName =
                    _deviceNames[device.deviceId] ??
                    (rawName == null || rawName.isEmpty
                        ? 'Unknown BLE device'
                        : rawName);
                final isConnecting = _connectingDeviceId == device.deviceId;
                final signal = device.rssi == null
                    ? 'Signal unavailable'
                    : '${device.rssi} dBm';

                return ListTile(
                  onTap: _connectingDeviceId == null
                      ? () => _connectAndRead(device)
                      : null,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF252D4C),
                    child: Icon(
                      Icons.bluetooth_rounded,
                      color: Color(0xFF8997FF),
                    ),
                  ),
                  title: Text(
                    displayName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    device.deviceId,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF9299AA),
                      fontSize: 11,
                    ),
                  ),
                  trailing: isConnecting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          signal,
                          style: const TextStyle(
                            color: Color(0xFF9299AA),
                            fontSize: 11,
                          ),
                        ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class PairingCard extends StatelessWidget {
  final VoidCallback onTap;

  const PairingCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF191D2B),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF343C60)),
          ),
          child: const Row(
            children: [
              Icon(Icons.qr_code_2_rounded, size: 38, color: Color(0xFF8997FF)),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connect using QR code',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Pair devices quickly and securely.',
                      style: TextStyle(color: Color(0xFF9299AA), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFF8997FF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
