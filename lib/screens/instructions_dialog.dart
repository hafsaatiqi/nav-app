import 'package:flutter/material.dart';
import '../models/map_node.dart';
import '../models/path_step.dart';
import '../services/map_service.dart';
import '../services/pathfinder.dart';

class InstructionsDialog extends StatelessWidget {
  final List<PathStep> path;
  final MapService mapService;

  InstructionsDialog({required this.path, required this.mapService});

  @override
  Widget build(BuildContext context) {
    double totalDist = 0;
    for (final step in path) {
      totalDist += step.distance;
    }

    return AlertDialog(
      title: Text('Route Instructions'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total nodes: ${path.length}'),
            Text('Estimated distance: ${totalDist.toStringAsFixed(2)} steps'),
            SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: path.length,
                itemBuilder: (context, idx) {
                  final step = path[idx];
                  final label = mapService.nodes[step.nodeId]?.label ?? step.nodeId;
                  String instruction = "";
                  if (idx == 0) {
                    instruction = "You are at the start.";
                  } else {
                    final prevStep = path[idx-1];
                    final angle = step.angle;
                    final distance = step.distance;
                    instruction = "Walk ${distance.toStringAsFixed(2)} steps towards $label at an angle of ${angle.toStringAsFixed(2)} degrees";
                  }

                  return ListTile(
                    leading: CircleAvatar(child: Text('${idx + 1}')),
                    title: Text(label),
                    subtitle: Text(instruction),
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
