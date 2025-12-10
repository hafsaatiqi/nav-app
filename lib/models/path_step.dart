class PathStep {
  final String nodeId;
  final double distance; // distance from the previous node in the path
  final double angle; // angle of the segment ending at this node, in degrees

  PathStep({required this.nodeId, this.distance = 0.0, this.angle = 0.0});
}
