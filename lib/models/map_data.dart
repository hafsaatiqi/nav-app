import 'map_node.dart';
import 'map_edge.dart';

class MapData {
  final Map<String, MapNode> nodes;
  final List<MapEdge> edges;
  final Map<String, String> anchors; // anchorId -> nodeId

  MapData({required this.nodes, required this.edges, required this.anchors});

  factory MapData.fromJson(Map<String, dynamic> json) {
    final nodesMap = <String, MapNode>{};
    (json['nodes'] as Map<String, dynamic>).forEach((k, v) {
      nodesMap[k] = MapNode.fromJson(k, v as Map<String, dynamic>);
    });

    final edgesList = <MapEdge>[];
    for (final e in (json['edges'] as List)) {
      edgesList.add(MapEdge.fromJson(e as List<dynamic>));
    }

    final anchorsMap = <String, String>{};
    if (json['anchors'] != null) {
      (json['anchors'] as Map<String, dynamic>).forEach((k, v) {
        if (v is Map<String, dynamic> && v['node'] != null) anchorsMap[k] = v['node'] as String;
      });
    }

    return MapData(nodes: nodesMap, edges: edgesList, anchors: anchorsMap);
  }
}
