import 'package:flutter/material.dart';
import 'map_service.dart';

class QrService {
  final MapService mapService;
  QrService(this.mapService);

  /// Given scanned payload, try to get nodeId and label.
  Map<String, String?> handlePayload(String payload) {
    final nodeId = mapService.resolveQrPayload(payload);
    final label = nodeId != null ? mapService.nodes[nodeId]!.label : null;
    return {'nodeId': nodeId, 'label': label};
  }
}
