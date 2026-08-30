import 'package:flutter/material.dart';

class NodeLegend extends StatelessWidget {
  const NodeLegend({super.key});

  Widget legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 6),

        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        legendItem(Colors.blue, 'Unvisited'),

        legendItem(Colors.orange, 'Queued'),

        legendItem(Colors.yellow, 'Visiting'),

        legendItem(Colors.green, 'Visited'),
      ],
    );
  }
}
