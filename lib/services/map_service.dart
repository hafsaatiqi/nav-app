import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/map_data.dart';
import '../models/map_node.dart';
import '../models/map_edge.dart';
import 'dart:math';

class MapService {
  late MapData _mapData;
  late Map<String, List<String>> adjacency; // nodeId -> neighbor nodeIds
  bool loaded = false;

  Future<void> loadFromAsset(String path) async {
    final raw = await rootBundle.loadString(path);
    final j = json.decode(raw) as Map<String, dynamic>;
    _mapData = MapData.fromJson(j);
    _buildAdjacency();
    loaded = true;
  }

  void _buildAdjacency() {
    adjacency = {};
    _mapData.nodes.keys.forEach((id) => adjacency[id] = []);
    for (final e in _mapData.edges) {
      adjacency[e.a]!.add(e.b);
      adjacency[e.b]!.add(e.a);
    }
  }

  Map<String, MapNode> get nodes => _mapData.nodes;
  Map<String, String> get anchors => _mapData.anchors;

  /// find node id by label (case-insensitive). Returns first match or null.
  String? findNodeIdByLabel(String label) {
    final lower = label.toLowerCase().trim();
    for (final kv in _mapData.nodes.entries) {
      if (kv.value.label.toLowerCase().trim() == lower) return kv.key;
    }
    return null;
  }

  /// try to resolve QR payload:
  /// - if equal to an anchor key, return anchor node
  /// - if JSON like {"name":"..."} tries label match
  /// - else tries plain label match
  String? resolveQrPayload(String payload) {
    final p = payload.trim();
    if (_mapData.anchors.containsKey(p)) return _mapData.anchors[p];
    // try JSON parse
    try {
      final obj = json.decode(p);
      if (obj is Map && obj['name'] != null) {
        final name = obj['name'].toString();
        return findNodeIdByLabel(name);
      }
    } catch (_) {}
    // plain text label
    return findNodeIdByLabel(p);
  }

  double euclideanDistance(String a, String b) {
    final na = _mapData.nodes[a]!;
    final nb = _mapData.nodes[b]!;
    final dx = na.x - nb.x;
    final dy = na.y - nb.y;
    return sqrt(dx * dx + dy * dy);
  }
}
