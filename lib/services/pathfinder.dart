import 'dart:collection';
import 'map_service.dart';
import 'dart:math';

import '../models/map_node.dart';
import '../models/path_step.dart';

class Pathfinder {
  final MapService mapService;

  Pathfinder(this.mapService);

  List<PathStep> findPath(String startId, String goalId) {
    final nodes = mapService.nodes;
    if (!nodes.containsKey(startId) || !nodes.containsKey(goalId)) return [];

    final openSet = <String>{startId};
    final cameFrom = <String, String>{};

    final gScore = <String, double>{};
    final fScore = <String, double>{};

    for (final id in nodes.keys) {
      gScore[id] = double.infinity;
      fScore[id] = double.infinity;
    }
    gScore[startId] = 0;
    fScore[startId] = _heuristic(startId, goalId);

    while (openSet.isNotEmpty) {
      // pick node in openSet with lowest fScore
      String current = openSet.reduce((a, b) => fScore[a]! < fScore[b]! ? a : b);
      if (current == goalId) {
        return _reconstructPath(cameFrom, current);
      }

      openSet.remove(current);

      final neighbors = mapService.adjacency[current] ?? [];
      for (final neighbor in neighbors) {
        // tentative gScore = g(current) + cost(current, neighbor)
        final tentativeG = gScore[current]! + _distanceBetween(current, neighbor);
        if (tentativeG < gScore[neighbor]!) {
          cameFrom[neighbor] = current;
          gScore[neighbor] = tentativeG;
          fScore[neighbor] = tentativeG + _heuristic(neighbor, goalId);
          if (!openSet.contains(neighbor)) openSet.add(neighbor);
        }
      }
    }

    return []; // no path
  }

  double _distanceBetween(String a, String b) => mapService.euclideanDistance(a, b);

  double _heuristic(String a, String b) => mapService.euclideanDistance(a, b);

  List<PathStep> _reconstructPath(Map<String, String> cameFrom, String current) {
    final path = <String>[];
    var cur = current;
    path.add(cur);
    while (cameFrom.containsKey(cur)) {
      cur = cameFrom[cur]!;
      path.insert(0, cur);
    }

    if (path.length < 2) {
      return path.map((nodeId) => PathStep(nodeId: nodeId)).toList();
    }

    final detailedPath = <PathStep>[];
    // First step has 0 distance and angle
    detailedPath.add(PathStep(nodeId: path.first));

    for (int i = 1; i < path.length; i++) {
      final prevNodeId = path[i - 1];
      final currNodeId = path[i];

      final prevNode = mapService.nodes[prevNodeId]!;
      final currNode = mapService.nodes[currNodeId]!;

      final distance = _distanceBetween(prevNodeId, currNodeId);

      final dx = currNode.x - prevNode.x;
      final dy = currNode.y - prevNode.y;
      final angle = atan2(dy, dx) * 180 / pi;

      detailedPath.add(PathStep(nodeId: currNodeId, distance: distance, angle: angle));
    }

    return detailedPath;
  }
}
