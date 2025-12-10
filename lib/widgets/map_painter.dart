import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/map_node.dart';

class MapPainter extends CustomPainter {
  final Map<String, MapNode> nodes;
  final List<List<String>> edges; // list of [a,b]
  final List<String> route; // ordered node ids
  final String? start;
  final String? end;

  // palette (you can also import from theme)
  static const Color nodeColor = Color(0xFFE64C4C); // red-ish
  static const Color routeColor = Color(0xFF00E5FF); // cyan-ish for route
  static const Color edgeColor = Color(0xFF7F8C8D); // muted grey
  static const Color startColor = Color(0xFF2ECC71);
  static const Color endColor = Color(0xFFF1C40F);

  MapPainter({
    required this.nodes,
    required this.edges,
    required this.route,
    this.start,
    this.end,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.isEmpty || size.width <= 0 || size.height <= 0) return;

    // compute bounding box
    double minX = double.infinity, minY = double.infinity, maxX = -double.infinity, maxY = -double.infinity;
    for (final n in nodes.values) {
      if (n.x < minX) minX = n.x;
      if (n.y < minY) minY = n.y;
      if (n.x > maxX) maxX = n.x;
      if (n.y > maxY) maxY = n.y;
    }

    // If all nodes degenerate, give small span
    final spanX = (maxX - minX).abs() < 1e-6 ? 1.0 : (maxX - minX);
    final spanY = (maxY - minY).abs() < 1e-6 ? 1.0 : (maxY - minY);

    // padding around map in pixels
    final padding = math.min(size.width, size.height) * 0.06; // scale padding with size

    // scale to fit while preserving aspect ratio
    final scaleX = (size.width - padding * 2) / spanX;
    final scaleY = (size.height - padding * 2) / spanY;
    double scale = math.min(scaleX, scaleY);

    // clamp scale to reasonable range to avoid extremely large/small circles
    scale = scale.clamp(10.0, 400.0);

    // translation to place minX/minY at padding
    Offset toCanvas(MapNode n) {
      final dx = (n.x - minX) * scale + padding;
      // invert Y so larger Y appears lower on screen (cartesian->canvas)
      final dy = size.height - ((n.y - minY) * scale + padding);
      return Offset(dx, dy);
    }

    // draw background grid lightly (optional) — subtle dotted grid based on steps
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Colors.white10;
    // small grid: draw few lines based on practical steps
    final steps = 6;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = padding + t * (size.width - padding * 2);
      canvas.drawLine(Offset(x, padding), Offset(x, size.height - padding), gridPaint);
      final y = padding + t * (size.height - padding * 2);
      canvas.drawLine(Offset(padding, y), Offset(size.width - padding, y), gridPaint);
    }

    // draw edges
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, scale * 0.02)
      ..color = edgeColor;
    for (final e in edges) {
      final a = nodes[e[0]];
      final b = nodes[e[1]];
      if (a == null || b == null) continue;
      canvas.drawLine(toCanvas(a), toCanvas(b), edgePaint);
    }

    // draw route (if present) with dashed-like thicker line
    if (route.length >= 2) {
      final routePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, scale * 0.035)
        ..color = routeColor
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < route.length - 1; i++) {
        final a = nodes[route[i]];
        final b = nodes[route[i + 1]];
        if (a == null || b == null) continue;
        canvas.drawLine(toCanvas(a), toCanvas(b), routePaint);
      }
    }

    // dynamic node radius & text size based on scale
    final nodeRadius = (scale * 0.06).clamp(4.0, 18.0);
    final labelFontSize = (scale * 0.035).clamp(10.0, 16.0);

    // draw nodes and labels
    for (final kv in nodes.entries) {
      final id = kv.key;
      final n = kv.value;
      final center = toCanvas(n);

      // node circle
      final isStart = start != null && id == start;
      final isEnd = end != null && id == end;
      final paint = Paint()..color = isStart ? startColor : (isEnd ? endColor : nodeColor);
      canvas.drawCircle(center, nodeRadius, paint);

      // draw label with rounded rect behind for readability
      final textStyle = TextStyle(
        color: Colors.white,
        fontSize: labelFontSize,
        fontWeight: FontWeight.w500,
      );
      final textSpan = TextSpan(text: n.label, style: textStyle);
      final tp = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      tp.layout(maxWidth: size.width * 0.5);

      // position label to the right-top of the node, but keep inside canvas
      final labelOffset = Offset(center.dx + nodeRadius + 6, center.dy - tp.height / 2);
      // background rect
      final bgPadding = 6.0;
      final rect = Rect.fromLTWH(labelOffset.dx - bgPadding, labelOffset.dy - bgPadding, tp.width + bgPadding * 2, tp.height + bgPadding * 2);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(6));
      final bgPaint = Paint()..color = Colors.black.withOpacity(0.45);
      canvas.drawRRect(rrect, bgPaint);

      tp.paint(canvas, Offset(labelOffset.dx, labelOffset.dy));
    }

    // draw highlighted start & end rings for clarity
    if (start != null && nodes.containsKey(start)) {
      final p = toCanvas(nodes[start]!);
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, nodeRadius * 0.7)
        ..color = startColor.withOpacity(0.9);
      canvas.drawCircle(p, nodeRadius + 6, ring);
    }
    if (end != null && nodes.containsKey(end)) {
      final p = toCanvas(nodes[end]!);
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, nodeRadius * 0.7)
        ..color = endColor.withOpacity(0.9);
      canvas.drawCircle(p, nodeRadius + 6, ring);
    }
  }

  @override
  bool shouldRepaint(covariant MapPainter old) {
    // Repaint when nodes/edges/route reference changes (simplified)
    return old.nodes != nodes || old.edges != edges || old.route != route || old.start != start || old.end != end;
  }
}
