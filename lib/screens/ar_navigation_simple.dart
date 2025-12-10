import 'package:flutter/material.dart';

class ArNavigationSimple extends StatelessWidget {
  final String startId;
  final String endId;
  const ArNavigationSimple({required this.startId, required this.endId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AR Navigation'),
        backgroundColor: Colors.purple,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('AR overlay placeholder\nStart: $startId\nEnd: $endId', textAlign: TextAlign.center),
            SizedBox(height: 12),
            Text('Implement camera + overlay in this screen', textAlign: TextAlign.center)
          ],
        ),
      ),
    );
  }
}
