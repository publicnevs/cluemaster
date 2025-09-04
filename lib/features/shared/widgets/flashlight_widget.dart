import 'dart:async';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';

class FlashlightWidget extends StatefulWidget {
  const FlashlightWidget({super.key});

  @override
  State<FlashlightWidget> createState() => _FlashlightWidgetState();
}

class _FlashlightWidgetState extends State<FlashlightWidget> {
  bool _isFlashOn = false;
  double _batteryLevel = 1.0; // 1.0 = 100%
  Timer? _batteryDrainTimer;
  late Future<bool> _isTorchAvailableFuture;

  @override
  void initState() {
    super.initState();
    _isTorchAvailableFuture = TorchLight.isTorchAvailable();
    _batteryLevel = 1.0; 
  }

  void _toggleFlashlight() {
    if (_batteryLevel <= 0 && !_isFlashOn) {
      _showErrorDialog('Die Batterie der Taschenlampe ist leer!');
      return;
    }

    setState(() {
      _isFlashOn = !_isFlashOn;
    });

    if (_isFlashOn) {
      _turnOnFlashlight();
      _startBatteryDrain();
    } else {
      _turnOffFlashlight();
      _stopBatteryDrain();
    }
  }

  Future<void> _turnOnFlashlight() async {
    try {
      await TorchLight.enableTorch();
    } on Exception catch (_) {
      _showErrorDialog('Taschenlampe konnte nicht eingeschaltet werden.');
    }
  }

  Future<void> _turnOffFlashlight() async {
    try {
      await TorchLight.disableTorch();
    } on Exception catch (_) {
      _showErrorDialog('Taschenlampe konnte nicht ausgeschaltet werden.');
    }
  }

  void _startBatteryDrain() {
    _batteryDrainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _batteryLevel -= 0.01; // Drain 1% every second
        if (_batteryLevel <= 0) {
          _batteryLevel = 0;
          _turnOffFlashlight();
          _stopBatteryDrain();
          _showErrorDialog('Die Batterie der Taschenlampe ist leer!');
        }
      });
    });
  }

  void _stopBatteryDrain() {
    _batteryDrainTimer?.cancel();
    _batteryDrainTimer = null;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fehler'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildBatteryIndicator() {
    IconData icon;
    Color color;

    if (_batteryLevel > 0.75) {
      icon = Icons.battery_full;
      color = Colors.green;
    } else if (_batteryLevel > 0.5) {
      icon = Icons.battery_3_bar;
      color = Colors.lightGreen;
    } else if (_batteryLevel > 0.25) {
      icon = Icons.battery_alert;
      color = Colors.orange;
    } else {
      icon = Icons.battery_alert;
      color = Colors.red;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(width: 8),
        Text(
          '${(_batteryLevel * 100).toInt()}%',
          style: TextStyle(fontSize: 20, color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isTorchAvailableFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final isAvailable = snapshot.data ?? false;

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isFlashOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
                size: 100,
                color: _isFlashOn ? Colors.yellow[400] : Colors.grey[600],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isAvailable ? _toggleFlashlight : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isFlashOn ? Colors.grey[800] : Colors.amber,
                  foregroundColor: _isFlashOn ? Colors.white : Colors.black,
                  minimumSize: const Size(200, 60),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  isAvailable 
                      ? (_isFlashOn ? 'AUSSCHALTEN' : 'EINSCHALTEN')
                      : 'NICHT VERFÜGBAR',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 32),
              _buildBatteryIndicator(),
            ],
          ),
        );
      },
    );
  }
}