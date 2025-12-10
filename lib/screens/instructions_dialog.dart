import 'package:flutter/material.dart';
import '../models/map_node.dart';
import '../services/map_service.dart';
import '../services/pathfinder.dart';

class InstructionsDialog extends StatelessWidget {
  final List<String> path;
  final MapService mapService;

  InstructionsDialog({required this.path, required this.mapService});

  @override
  Widget build(BuildContext context) {
    double totalDist = 0;
    for (int i = 0; i < path.length - 1; i++) {
      totalDist += mapService.euclideanDistance(path[i], path[i + 1]);
    }

    return AlertDialog(
      title: Text('Route Instructions'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total nodes: ${path.length}'),
            Text('Estimated distance (tiles units): ${totalDist.toStringAsFixed(2)}'),
            SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: path.length,
                itemBuilder: (context, idx) {
                  final id = path[idx];
                  final label = mapService.nodes[id]?.label ?? id;
                  return ListTile(
                    leading: CircleAvatar(child: Text('${idx + 1}')),
                    title: Text(label),
                    subtitle: Text(id),
                  );
                },
              ),
            )
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('CLOSE')),
        ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(true); // start navigation
            },
            child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.navigation), SizedBox(width: 8), Text('START')]))
      ],
    );
  }
}
