class MapEdge {
  final String a;
  final String b;
  MapEdge({required this.a, required this.b});

  factory MapEdge.fromJson(List<dynamic> arr) {
    return MapEdge(a: arr[0] as String, b: arr[1] as String);
  }
}
