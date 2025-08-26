import 'dart:async';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart'; // <-- Add this line

class SendPage extends StatefulWidget {
  const SendPage({Key? key}) : super(key: key);

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  BluetoothDevice? selectedDevice;
  bool isConnected = false;
  List<ScanResult> devices = [];
  bool scanning = false;
  String? _selectedFilePath;

  void _startScan() async {
    setState(() {
      devices.clear();
      scanning = true;
    });
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
    FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        devices = results;
      });
    });
    await Future.delayed(const Duration(seconds: 4));
    setState(() {
      scanning = false;
    });
    FlutterBluePlus.stopScan();
  }

  void _connectToDevice(BluetoothDevice device) async {
    setState(() {
      selectedDevice = device;
    });
    await device.connect();
    setState(() {
      isConnected = true;
    });
  }

  void _showConnectDialog(BuildContext context) {
    _startScan();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: const Color.fromARGB(255, 3, 7, 31),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Find devices',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 250,
            child: scanning
                ? const Center(child: CircularProgressIndicator())
                : devices.isEmpty
                    ? const Center(child: Text('No devices found', style: TextStyle(color: Colors.white70)))
                    : ListView.builder(
                        itemCount: devices.length,
                        itemBuilder: (context, index) {
                          final device = devices[index].device;
                          final isSelected = selectedDevice?.id == device.id;
                          return ListTile(
                            leading: Icon(Icons.devices, color: isSelected ? Colors.blueAccent : Colors.white),
                            title: Text(device.name.isNotEmpty ? device.name : 'Unknown Device',
                                style: TextStyle(color: isSelected ? Colors.blueAccent : Colors.white)),
                            tileColor: isSelected ? Colors.white24 : Colors.transparent,
                            onTap: () async {
                              setStateDialog(() {
                                selectedDevice = device;
                              });
                              _connectToDevice(device);
                              setStateDialog(() {});
                              setState(() {});
                            },
                          );
                        },
                      ),
          ),
          actions: [
            TextButton(
              child: const Text('Close', style: TextStyle(color: Colors.white70)),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFilePath = result.files.single.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 3, 7, 31),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.upload_rounded, color: Colors.white, size: 28),
            const SizedBox(width: 8),
            const Text(
              'Send File',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                fontSize: 22,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color.fromARGB(255, 3, 7, 31),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1A237E),
                      Color(0xFF4B006E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(28),
                child: const Icon(
                  Icons.upload_file_rounded,
                  size: 64,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Ready to send your file!',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white.withOpacity(0.92),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Choose a file below and share it via Bluetooth.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              Container(
                width: 220,
                height: 56,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1A237E),
                      Color(0xFF4B006E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    elevation: 8,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.folder_open_rounded, size: 28),
                  label: const Text(
                    'Choose File',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: _pickFile,
                ),
              ),
              if (_selectedFilePath != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Selected: $_selectedFilePath ',
                    style: const TextStyle(color: Colors.white70),
                  ),
                    
                ),

              if (_selectedFilePath == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'No file selected',
                    style: TextStyle(color: Colors.white70),
                  ),  
                ),
                
                
              const SizedBox(height: 24),

              Container(
                width: 220,
                height: 56,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1A237E),
                      Color(0xFF4B006E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    elevation: 8,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.bluetooth, size: 28),
                  label: Text(
                    isConnected ? 'Connected' : 'Connect',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: isConnected ? null : () => _showConnectDialog(context),
                ),
              ),
              Container(
                width: 220,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1A237E),
                      Color(0xFF4B006E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    elevation: 8,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 28),
                  label: const Text(
                    'Send',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: isConnected
                      ? () {
                          // TODO: Implement send file action
                        }
                      : null,
                ),
              ),
              const Spacer(),
              const Text(
                'Bluetooth must be enabled on both devices.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
                  
            ],
          ),
        ),
      ),
    );
  }
}