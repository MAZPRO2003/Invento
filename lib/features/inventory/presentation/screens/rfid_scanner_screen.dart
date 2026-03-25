import 'package:flutter/material.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';

class RfidScannerScreen extends StatefulWidget {
  const RfidScannerScreen({super.key});

  @override
  State<RfidScannerScreen> createState() => _RfidScannerScreenState();
}

class _RfidScannerScreenState extends State<RfidScannerScreen> {
  bool _isScanning = false;
  final List<String> _foundTags = [];

  void _toggleScan() {
    setState(() {
      _isScanning = !_isScanning;
      if (_isScanning) {
        _foundTags.clear();
        _simulateScan();
      }
    });
  }

  void _simulateScan() async {
    final mockTags = ['RFID-99283-A', 'RFID-11203-B', 'RFID-77261-X', 'RFID-00192-M'];
    for (var tag in mockTags) {
      if (!_isScanning) break;
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        setState(() {
          _foundTags.add(tag);
        });
      }
    }
    if (mounted) {
      setState(() {
        _isScanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RFID Batch Scanner')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.sensors,
                  size: 100,
                  color: _isScanning ? AppColors.primary : Colors.grey .withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  _isScanning ? 'Scanning for nearby tags...' : 'Ready to scan',
                  style: AppTextStyles.bodyLarge,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _foundTags.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.tag, color: AppColors.primary),
                  title: Text(_foundTags[index]),
                  subtitle: const Text('Detected'),
                  trailing: const Icon(Icons.check_circle, color: AppColors.success),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleScan,
        label: Text(_isScanning ? 'Stop Search' : 'Start RFID Scan'),
        icon: Icon(_isScanning ? Icons.stop : Icons.play_arrow),
        backgroundColor: _isScanning ? AppColors.error : AppColors.primary,
      ),
    );
  }
}
