import 'dart:async';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:js/js.dart';

// JavaScript interop for Web NFC API
@JS('NDEFReader')
external Object? get ndefReader;

@JS()
@anonymous
class NDEFReader {
  external factory NDEFReader();
  external dynamic scan();
  external void addEventListener(String type, Function callback);
}

@JS()
@anonymous
class NDEFReadingEvent {
  external String get serialNumber;
  external NDEFMessage get message;
}

@JS()
@anonymous
class NDEFMessage {
  external List<dynamic> get records;
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TapandStamp NFC Test',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const NFCTestPage(),
    );
  }
}

class NFCTestPage extends StatefulWidget {
  const NFCTestPage({Key? key}) : super(key: key);

  @override
  State<NFCTestPage> createState() => _NFCTestPageState();
}

class _NFCTestPageState extends State<NFCTestPage> {
  final List<NFCTapRecord> _tapRecords = [];
  bool _isScanning = false;
  bool _isNFCSupported = false;
  String _statusMessage = 'Checking NFC support...';
  final DateFormat _timeFormat = DateFormat('HH:mm:ss.SSS');

  @override
  void initState() {
    super.initState();
    _checkNFCSupport();
    _checkUrlParameters();
  }

  // Check if device arrived via NFC tag URL (iOS method)
  void _checkUrlParameters() {
    final uri = Uri.parse(html.window.location.href);
    final tagId = uri.queryParameters['nfc'];

    if (tagId != null && tagId.isNotEmpty) {
      _addTapRecord('iOS URL', tagId);
      // Clear URL parameter for next tap
      html.window.history.replaceState(null, '', uri.path);
    }
  }

  // Check Web NFC API support (Android Chrome)
  void _checkNFCSupport() {
    try {
      if (ndefReader != null) {
        setState(() {
          _isNFCSupported = true;
          _statusMessage = 'Web NFC API supported (Android Chrome)';
        });
      } else {
        setState(() {
          _isNFCSupported = false;
          _statusMessage = 'Web NFC API not supported.\n\niPhone: Use NFC tag with URL\nAndroid: Use Chrome browser';
        });
      }
    } catch (e) {
      setState(() {
        _isNFCSupported = false;
        _statusMessage = 'NFC not available: $e';
      });
    }
  }

  // Start NFC scanning (Android Web NFC API)
  Future<void> _startNFCScanning() async {
    if (!_isNFCSupported) {
      _showSnackBar('Web NFC API not supported on this device');
      return;
    }

    try {
      setState(() {
        _isScanning = true;
        _statusMessage = 'Ready to scan NFC tags...';
      });

      final reader = NDEFReader();
      await reader.scan();

      // Listen for NFC reads
      reader.addEventListener('reading', allowInterop((event) {
        final ndefEvent = event as NDEFReadingEvent;
        final serialNumber = ndefEvent.serialNumber;
        _addTapRecord('Android NFC', serialNumber);
      }));

      _showSnackBar('NFC scanning started - tap a tag');
    } catch (e) {
      setState(() {
        _isScanning = false;
        _statusMessage = 'Error starting NFC scan: $e';
      });
      _showSnackBar('Failed to start NFC scanning');
    }
  }

  void _addTapRecord(String method, String tagId) {
    setState(() {
      _tapRecords.insert(0, NFCTapRecord(
        method: method,
        tagId: tagId,
        timestamp: DateTime.now(),
      ));
    });
    _showSnackBar('Tag detected: $tagId');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearRecords() {
    setState(() {
      _tapRecords.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TapandStamp NFC Test'),
        actions: [
          if (_tapRecords.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearRecords,
              tooltip: 'Clear records',
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isNFCSupported ? Colors.green.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isNFCSupported ? Colors.green : Colors.orange,
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isNFCSupported ? Icons.check_circle : Icons.info,
                        color: _isNFCSupported ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusMessage,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (_isScanning) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    const Text(
                      'Scanning... Tap your NFC tag',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Action Button
            if (_isNFCSupported && !_isScanning)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _startNFCScanning,
                    icon: const Icon(Icons.nfc, size: 28),
                    label: const Text(
                      'Start NFC Scanning',
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),

            // Tap Count
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Total Taps: ${_tapRecords.length}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Tap Records List
            Expanded(
              child: _tapRecords.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.tap_and_play,
                            size: 80,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No taps yet',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isNFCSupported
                                ? 'Press the button above to start scanning'
                                : 'Tap an NFC tag to get started',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _tapRecords.length,
                      itemBuilder: (context, index) {
                        final record = _tapRecords[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: record.method.contains('iOS')
                                  ? Colors.purple
                                  : Colors.blue,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              record.tagId,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontFamily: 'monospace',
                              ),
                            ),
                            subtitle: Text(
                              '${record.method} • ${_timeFormat.format(record.timestamp)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            trailing: Icon(
                              record.method.contains('iOS')
                                  ? Icons.phone_iphone
                                  : Icons.nfc,
                              color: Colors.grey.shade400,
                            ),
                          ),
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

class NFCTapRecord {
  final String method;
  final String tagId;
  final DateTime timestamp;

  NFCTapRecord({
    required this.method,
    required this.tagId,
    required this.timestamp,
  });
}
