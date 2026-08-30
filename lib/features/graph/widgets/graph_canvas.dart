import 'package:flutter/material.dart';

import '../domain/graph_models.dart';

class GraphCanvas extends StatefulWidget {
  const GraphCanvas({
    super.key,
    required this.graph,
    required this.step,
    required this.start,
    required this.directed,
    required this.selectedVertexId,
    required this.editing,
    required this.connecting,
    required this.onVertexAdded,
    required this.onVertexMoved,
    required this.onVertexTapped,
  });

  final GraphData graph;
  final GraphStep? step;
  final String start;
  final bool directed;
  final String? selectedVertexId;
  final bool editing;
  final bool connecting;
  final ValueChanged<Offset> onVertexAdded;
  final void Function(String id, Offset position) onVertexMoved;
  final ValueChanged<String> onVertexTapped;

  @override
  State<GraphCanvas> createState() => _GraphCanvasState();
}

class _GraphCanvasState extends State<GraphCanvas> {
  String? _draggedId;

  GraphVertex? _vertexAt(Offset position) {
    for (final vertex in widget.graph.vertices) {
      if ((vertex.position - position).distance <= 28) return vertex;
    }
    return null;
  }

  Offset _withinCanvas(Offset position) => Offset(
    position.dx.clamp(30, 330).toDouble(),
    position.dy.clamp(30, 320).toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.08,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: !widget.editing
              ? null
              : (details) {
                  final vertex = _vertexAt(details.localPosition);
                  if (vertex != null) {
                    widget.onVertexTapped(vertex.id);
                  } else if (!widget.connecting) {
                    widget.onVertexAdded(_withinCanvas(details.localPosition));
                  }
                },
          onPanStart: !widget.editing || widget.connecting
              ? null
              : (details) => _draggedId = _vertexAt(details.localPosition)?.id,
          onPanUpdate: !widget.editing || widget.connecting
              ? null
              : (details) {
                  if (_draggedId != null) {
                    widget.onVertexMoved(
                      _draggedId!,
                      _withinCanvas(details.localPosition),
                    );
                  }
                },
          onPanEnd: (_) => _draggedId = null,
          child: CustomPaint(
            painter: _GraphPainter(
              graph: widget.graph,
              step: widget.step,
              start: widget.start,
              directed: widget.directed,
              selectedVertexId: widget.selectedVertexId,
            ),
          ),
        ),
      ),
    );
  }
}

class _GraphPainter extends CustomPainter {
  const _GraphPainter({
    required this.graph,
    required this.step,
    required this.start,
    required this.directed,
    required this.selectedVertexId,
  });

  final GraphData graph;
  final GraphStep? step;
  final String start;
  final bool directed;
  final String? selectedVertexId;

  @override
  void paint(Canvas canvas, Size size) {
    final vertexById = {for (final vertex in graph.vertices) vertex.id: vertex};
    final labels = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    for (final edge in graph.edges) {
      final from = vertexById[edge.from]!;
      final to = vertexById[edge.to]!;
      final active =
          step?.activeEdge?.key == edge.key ||
          (step?.activeEdge?.from == edge.to &&
              step?.activeEdge?.to == edge.from);
      final highlighted =
          step?.highlightedEdges.contains(edge.undirectedKey) ?? false;
      canvas.drawLine(
        from.position,
        to.position,
        Paint()
          ..color = active
              ? Colors.deepOrange
              : highlighted
              ? Colors.green
              : Colors.blueGrey
          ..strokeWidth = active || highlighted ? 5 : 2.5,
      );
      if (directed) {
        _drawArrow(
          canvas,
          from.position,
          to.position,
          active ? Colors.deepOrange : Colors.blueGrey,
        );
      }
      final midpoint = Offset(
        (from.position.dx + to.position.dx) / 2,
        (from.position.dy + to.position.dy) / 2,
      );
      labels.text = TextSpan(
        text: '${edge.weight}',
        style: const TextStyle(
          color: Colors.deepPurple,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
      labels.layout();
      canvas.drawCircle(midpoint, 13, Paint()..color = Colors.white);
      labels.paint(
        canvas,
        midpoint - Offset(labels.width / 2, labels.height / 2),
      );
    }

    for (final vertex in graph.vertices) {
      final isCurrent = step?.current == vertex.id;
      final isFrontier = step?.frontier.contains(vertex.id) ?? false;
      final isVisited = step?.visited.contains(vertex.id) ?? false;
      final color = isCurrent
          ? Colors.amberAccent
          : isFrontier
          ? Colors.orange.shade600
          : isVisited
          ? Colors.green
          : Colors.blue.shade700;
      if (vertex.id == selectedVertexId) {
        canvas.drawCircle(
          vertex.position,
          29,
          Paint()
            ..color = Colors.deepOrange
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      if (vertex.id == start) {
        canvas.drawCircle(
          vertex.position,
          31,
          Paint()
            ..color = Colors.deepPurple
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      canvas.drawCircle(vertex.position, 24, Paint()..color = color);
      labels.text = TextSpan(
        text: vertex.id,
        style: TextStyle(
          color: isCurrent ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      );
      labels.layout();
      labels.paint(
        canvas,
        vertex.position - Offset(labels.width / 2, labels.height / 2),
      );
      final distance = step?.distances[vertex.id];
      if (distance != null) {
        final text = distance >= (1 << 30) ? '∞' : '$distance';
        labels.text = TextSpan(
          text: text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        );
        labels.layout();
        labels.paint(canvas, vertex.position + Offset(27, -27));
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset from, Offset to, Color color) {
    final direction = (to - from) / (to - from).distance;
    final tip = to - direction * 28;
    final perpendicular = Offset(-direction.dy, direction.dx);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        (tip - direction * 10 + perpendicular * 7).dx,
        (tip - direction * 10 + perpendicular * 7).dy,
      )
      ..lineTo(
        (tip - direction * 10 - perpendicular * 7).dx,
        (tip - direction * 10 - perpendicular * 7).dy,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) =>
      graph != oldDelegate.graph ||
      step != oldDelegate.step ||
      start != oldDelegate.start ||
      directed != oldDelegate.directed ||
      selectedVertexId != oldDelegate.selectedVertexId;
}
