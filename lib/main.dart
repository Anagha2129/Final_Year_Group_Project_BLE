import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const CaptionApp());
}

class CaptionApp extends StatelessWidget {
  const CaptionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: CaptionHome(),
    );
  }
}

class CaptionHome extends StatefulWidget {
  const CaptionHome({super.key});

  @override
  State<CaptionHome> createState() => _CaptionHomeState();
}

class _CaptionHomeState extends State<CaptionHome> {

  final TextEditingController _controller = TextEditingController();

  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  BluetoothDevice? _connectedDevice;

  List<int> audioBuffer = [];
  int totalBytes = 0;

  bool audioSaved = false;

  final AudioPlayer player = AudioPlayer();

  // Save received WAV file
  Future<void> saveAudioFile() async {

    final directory = await getApplicationDocumentsDirectory();

    final file = File("${directory.path}/received_audio.wav");

    await file.writeAsBytes(Uint8List.fromList(audioBuffer));

    print("Saved audio file to: ${file.path}");
  }

  // Play saved audio
  Future<void> playSavedAudio() async {

    final directory = await getApplicationDocumentsDirectory();

    final filePath = "${directory.path}/received_audio.wav";

    print("Playing: $filePath");

    await player.play(DeviceFileSource(filePath));
  }

  void _sendText() {
    final text = _controller.text;
    if (text.isNotEmpty) {
      print("Caption sent: $text");
      _controller.clear();
    }
  }

  // BLE Scan
  void _startBleScan() async {

    setState(() {
      _scanResults.clear();
      _isScanning = true;
    });

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 15),
      androidScanMode: AndroidScanMode.lowLatency,
    );

    FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        _scanResults = results;
      });
    });

    await Future.delayed(const Duration(seconds: 15));

    setState(() {
      _isScanning = false;
    });
  }

  // Connect to BLE device
  void _connectToDevice(BluetoothDevice device) async {

    try {

      await device.connect(timeout: const Duration(seconds: 10));

      setState(() {
        _connectedDevice = device;
      });

      print("Connected to ${device.name}");

      List<BluetoothService> services = await device.discoverServices();

      for (BluetoothService service in services) {

        for (BluetoothCharacteristic c in service.characteristics) {

          if (c.uuid.toString() ==
              "12345678-1234-5678-1234-56789abcdef1") {

            print("Found SmartGlasses characteristic");

            await c.setNotifyValue(true);

            c.lastValueStream.listen((value) {

              if (value.isEmpty) return;

              audioBuffer.addAll(value);
              totalBytes += value.length;

              print("Received chunk: ${value.length}");
              print("Total received: $totalBytes");

              setState(() {});

              // Save once enough bytes received
              if (!audioSaved && totalBytes > 200000) {

                audioSaved = true;

                saveAudioFile();

                print("Audio transfer complete");

              }

            });
          }
        }
      }

    } catch (e) {

      print("Connection failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Glasses Controller"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Enter caption text",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: _sendText,
              child: const Text("Send Caption"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _isScanning ? null : _startBleScan,
              child: Text(_isScanning ? "Scanning..." : "Scan BLE Devices"),
            ),

            const SizedBox(height: 10),

            if (_connectedDevice != null)
              Text(
                "Connected: ${_connectedDevice!.name}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  const Text(
                    "Audio Transfer",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text("Bytes received: $totalBytes"),
                ],
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: playSavedAudio,
              child: const Text("Play Received Audio"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: _scanResults.length,
                itemBuilder: (context, index) {

                  final result = _scanResults[index];
                  final device = result.device;

                  return ListTile(
                    title: Text(
                      device.name.isNotEmpty
                          ? device.name
                          : device.id.toString(),
                    ),
                    subtitle: Text(device.id.toString()),
                    trailing: Text("RSSI: ${result.rssi}"),
                    onTap: () => _connectToDevice(device),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}