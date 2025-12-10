import 'package:flutter/material.dart';
import '../models/path_step.dart';
import '../services/map_service.dart';
import '../services/pathfinder.dart';
import '../services/qr_service.dart';
import '../widgets/map_painter.dart';
import 'qr_scanner_screen.dart';
import 'ar_navigation_simple.dart';
import 'instructions_dialog.dart';
import '../models/map_node.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? currentNodeId;
  String? destinationNodeId;
  List<PathStep> currentPath = [];
  bool mapLoaded = false;

  late MapService mapService;
  late Pathfinder pathfinder;
  late QrService qrService;

  @override
  void initState() {
    super.initState();
    mapService = MapService();
    pathfinder = Pathfinder(mapService);
    qrService = QrService(mapService);
    _loadMap();
  }

  Future<void> _loadMap() async {
    await mapService.loadFromAsset('assets/map.json');
    setState(() => mapLoaded = true);
  }

  void _onScannedPayload(String payload) {
    final res = qrService.handlePayload(payload);
    final nodeId = res['nodeId'];
    final label = res['label'];

    if (nodeId != null) {
      setState(() => currentNodeId = nodeId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ QR Scanned: $label')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Invalid QR')),
      );
    }
  }

  void _computePath() {
    if (currentNodeId == null || destinationNodeId == null) return;
    setState(() {
      currentPath =
          pathfinder.findPath(currentNodeId!, destinationNodeId!);
    });
  }

  void _openInstructions() async {
    if (currentNodeId == null || destinationNodeId == null) return;

    final path = pathfinder.findPath(currentNodeId!, destinationNodeId!);
    if (path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No path found')),
      );
      return;
    }

    final start = await showDialog<bool>(
      context: context,
      builder: (_) => InstructionsDialog(
        path: path,
        mapService: mapService,
      ),
    );

    if (start == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🚀 Navigation started!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!mapLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final nodes = mapService.nodes;

    // Deduplicate edges
    final seen = <String>{};
    final edges = <List<String>>[];
    mapService.adjacency.forEach((a, list) {
      for (final b in list) {
        final key = a.compareTo(b) < 0 ? "$a|$b" : "$b|$a";
        if (!seen.contains(key)) {
          seen.add(key);
          edges.add([a, b]);
        }
      }
    });

    // --- Calculate map aspect ratio from data ---
    double minX = 0, minY = 0, maxX = 1, maxY = 1;
    if (nodes.isNotEmpty) {
      minX = double.infinity;
      minY = double.infinity;
      maxX = -double.infinity;
      maxY = -double.infinity;
      for (final n in nodes.values) {
        if (n.x < minX) minX = n.x;
        if (n.y < minY) minY = n.y;
        if (n.x > maxX) maxX = n.x;
        if (n.y > maxY) maxY = n.y;
      }
    }
    final spanX = (maxX - minX).abs() < 1.0 ? 100.0 : (maxX - minX);
    final spanY = (maxY - minY).abs() < 1.0 ? 100.0 : (maxY - minY);
    final mapAspectRatio = spanX / spanY;


    // Theme colors
    const maroon = Color(0xFF4B0A0A);
    const navy = Color(0xFF0A1A2F);
    const darkYellow = Color(0xFFB28F00);

    return Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        backgroundColor: maroon,
        title: const Text("EE Building Navigator"),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              // CURRENT LOCATION CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF102235),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: maroon,
                      child:
                      const Icon(Icons.location_on, color: Colors.white),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("CURRENT LOCATION",
                              style: TextStyle(
                                fontSize: 12,
                                color: darkYellow,
                                fontWeight: FontWeight.bold,
                              )),

                          const SizedBox(height: 4),

                          Text(
                            currentNodeId != null
                                ? nodes[currentNodeId!]!.label
                                : "Not scanned",
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16),
                          ),

                          if (currentNodeId != null)
                            Text(
                              currentNodeId!,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12),
                            ),
                        ],
                      ),
                    ),

                    ElevatedButton.icon(
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text("SCAN"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: maroon,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        final scanned = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QRScannerScreen(),
                          ),
                        );
                        if (scanned != null) _onScannedPayload(scanned);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // DROPDOWN + BUTTON
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      isDense: true,
                      dropdownColor: navy,
                      value: destinationNodeId,
                      decoration: InputDecoration(
                        labelText: "Select Destination",
                        labelStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: const Color(0xFF0F2946),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: nodes.entries.map((e) {
                        return DropdownMenuItem(
                          value: e.key,
                          child: Text(
                            e.value.label,
                            style: const TextStyle(color: Colors.white),
                          ),
                        );
                      }).toList(),
                      onChanged: (v) {
                        setState(() => destinationNodeId = v);
                        _computePath();
                      },
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: (currentNodeId != null &&
                          destinationNodeId != null)
                          ? _openInstructions
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: maroon,
                        disabledBackgroundColor: Colors.grey,
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("GET NAV"),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // AR BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (currentNodeId != null &&
                      destinationNodeId != null)
                      ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArNavigationSimple(
                          startId: currentNodeId!,
                          endId: destinationNodeId!,
                        ),
                      ),
                    );
                  }
                      : null,
                  icon: const Icon(Icons.camera),
                  label: const Text("START AR NAVIGATION"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: maroon,
                    disabledBackgroundColor: Colors.grey,
                    padding:
                    const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // MAP (FULL SIZE FIXED)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF081624),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: InteractiveViewer(
                    panEnabled: true,
                    scaleEnabled: true,
                    minScale: 0.3,
                    maxScale: 5.0,
                    boundaryMargin: const EdgeInsets.all(double.infinity),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final viewHeight = constraints.maxHeight;
                        // Size the canvas based on the map's aspect ratio
                        final mapCanvasHeight = viewHeight;
                        final mapCanvasWidth = mapCanvasHeight * mapAspectRatio;

                        return CustomPaint(
                          size: Size(mapCanvasWidth, mapCanvasHeight),
                          painter: MapPainter(
                            nodes: nodes,
                            edges: edges,
                            route: currentPath.map((s) => s.nodeId).toList(),
                            start: currentNodeId,
                            end: destinationNodeId,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // LEGEND
              SizedBox(
                height: 32,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _legend("Start", Colors.green),
                      _legend("End", Colors.orange),
                      _legend("Route", Colors.cyan),
                      _legend("Node", Colors.red),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(String lbl, Color c) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Row(
        children: [
          Container(width: 10, height: 10, color: c),
          const SizedBox(width: 6),
          Text(lbl, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
