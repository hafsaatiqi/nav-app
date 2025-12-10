import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _hasScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan QR Code"),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_hasScanned) return; // Avoid duplicates
              _hasScanned = true;

              final barcode = capture.barcodes.first;
              final String? raw = barcode.rawValue;

              if (raw == null) {
                Navigator.pop(context, null);
                return;
              }

              String extractedLocation = raw.trim();

              // If the QR is JSON → {"name": "Male Washroom"}
              try {
                final decoded = jsonDecode(raw);
                if (decoded is Map && decoded.containsKey("label")) {
                  extractedLocation = decoded["label"];
                }
              } catch (_) {
                // Not JSON → we use raw text as-is
              }

              Navigator.pop(context, extractedLocation);
            },
          ),

          // Optional overlay
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              padding: const EdgeInsets.all(12),
              color: Colors.black54,
              child: const Text(
                "Point camera at QR code",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          )
        ],
      ),
    );
  }
}
