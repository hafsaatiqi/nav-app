// import 'package:flutter/material.dart';
// import 'package:qr_code_scanner/qr_code_scanner.dart';
//
// class QrScanScreen extends StatefulWidget {
//   final Function(String) onScanned;
//   QrScanScreen({required this.onScanned});
//
//   @override
//   State<QrScanScreen> createState() => _QrScanScreenState();
// }
//
// class _QrScanScreenState extends State<QrScanScreen> {
//   final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
//   QRViewController? controller;
//
//   @override
//   void dispose() {
//     controller?.dispose();
//     super.dispose();
//   }
//
//   void _onQRViewCreated(QRViewController ctrl) {
//     this.controller = ctrl;
//     ctrl.scannedDataStream.listen((event) {
//       if (event.code != null) {
//         controller?.pauseCamera();
//         widget.onScanned(event.code!);
//         Navigator.of(context).pop();
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Scan QR'), backgroundColor: Colors.blue),
//       body: Column(
//         children: [
//           Expanded(
//             flex: 4,
//             child: QRView(key: qrKey, onQRViewCreated: _onQRViewCreated),
//           ),
//           Expanded(
//               flex: 1,
//               child: Center(
//                 child: Text('Point camera at QR code\nFormat: {"name":"Location"} or plain text'),
//               ))
//         ],
//       ),
//     );
//   }
// }
