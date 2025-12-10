class MapNode {
  final String id;
  final double x;
  final double y;
  final String label;

  MapNode({required this.id, required this.x, required this.y, required this.label});

  factory MapNode.fromJson(String id, Map<String, dynamic> j) {
    return MapNode(
      id: id,
      x: (j['x'] as num).toDouble(),
      y: (j['y'] as num).toDouble(),
      label: j['label']?.toString() ?? id,
    );
  }
}
