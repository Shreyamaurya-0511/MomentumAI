import 'package:flutter/material.dart';

import '../domain/tree_engine.dart';

class TreeScreen extends StatefulWidget {
  const TreeScreen({super.key});

  @override
  State<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends State<TreeScreen> {
  final _input = TextEditingController();
  final _engine = TreeEngine();
  final List<int> _values = [50, 30, 70, 20, 40, 60, 80];
  TreeTraversal _traversal = TreeTraversal.inorder;
  List<TreeStep> _steps = const [];
  int _stepIndex = -1;
  bool _running = false;
  double _speed = 1;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_running) return;
    final steps = _engine.traverse(_engine.build(_values), _traversal);
    setState(() {
      _steps = steps;
      _stepIndex = 0;
      _running = true;
    });
    for (var index = 1; index < steps.length; index++) {
      await Future<void>.delayed(
        Duration(milliseconds: (700 / _speed).round()),
      );
      if (!mounted) return;
      setState(() => _stepIndex = index);
    }
    if (mounted) setState(() => _running = false);
  }

  void _insert() {
    final value = int.tryParse(_input.text);
    if (value == null || _values.contains(value) || _values.length >= 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a unique integer (maximum 15 nodes).'),
        ),
      );
      return;
    }
    setState(() {
      _values.add(value);
      _steps = const [];
      _stepIndex = -1;
      _input.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final root = _engine.build(_values);
    final step = _stepIndex >= 0 ? _steps[_stepIndex] : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Tree Lab')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Build a BST and trace each visit.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text('Smaller values go left; larger values go right.'),
          const SizedBox(height: 16),
          SizedBox(
            height: 310,
            child: CustomPaint(
              painter: _TreePainter(
                root: root,
                visited: step?.visited.toSet() ?? const {},
                current: step?.current,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  enabled: !_running,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Insert node value',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _insert(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _running ? null : _insert,
                child: const Text('Insert'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TreeTraversal>(
            key: ValueKey(_traversal),
            initialValue: _traversal,
            decoration: const InputDecoration(
              labelText: 'Traversal',
              border: OutlineInputBorder(),
            ),
            items: TreeTraversal.values
                .map(
                  (value) =>
                      DropdownMenuItem(value: value, child: Text(value.label)),
                )
                .toList(),
            onChanged: _running
                ? null
                : (value) => setState(() => _traversal = value!),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _running ? null : _run,
                icon: const Icon(Icons.play_arrow),
                label: Text(_running ? 'Running…' : 'Run traversal'),
              ),
              TextButton.icon(
                onPressed: _running
                    ? null
                    : () => setState(() {
                        _steps = const [];
                        _stepIndex = -1;
                      }),
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _traversal.label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text('Rule: ${_traversal.rule}'),
                  const SizedBox(height: 10),
                  Text(
                    'Step: ${_stepIndex < 0 ? 0 : _stepIndex + 1} / ${_steps.length}',
                  ),
                  Text(
                    step?.message ??
                        'Insert values, choose a traversal, then run it.',
                  ),
                  if (!_running && _steps.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      'Final traversal: ${step!.visited.join(' → ')}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TreeSpeed(
            value: _speed,
            enabled: !_running,
            onChanged: (value) => setState(() => _speed = value),
          ),
        ],
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  const _TreePainter({
    required this.root,
    required this.visited,
    required this.current,
  });
  final BstNode? root;
  final Set<int> visited;
  final int? current;

  @override
  void paint(Canvas canvas, Size size) {
    final positions = <int, Offset>{};
    void position(BstNode? node, double min, double max, int depth) {
      if (node == null) return;
      final point = Offset((min + max) / 2, 40 + depth * 72);
      positions[node.value] = point;
      position(node.left, min, point.dx, depth + 1);
      position(node.right, point.dx, max, depth + 1);
    }

    position(root, 24, size.width - 24, 0);
    void edges(BstNode? node) {
      if (node == null) return;
      final from = positions[node.value]!;
      for (final child in [node.left, node.right]) {
        if (child != null) {
          canvas.drawLine(
            from,
            positions[child.value]!,
            Paint()
              ..color = Colors.blueGrey
              ..strokeWidth = 2,
          );
        }
      }
      edges(node.left);
      edges(node.right);
    }

    edges(root);
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    for (final entry in positions.entries) {
      final color = entry.key == current
          ? Colors.amber
          : visited.contains(entry.key)
          ? Colors.green
          : Colors.blue;
      canvas.drawCircle(entry.value, 24, Paint()..color = color);
      painter.text = TextSpan(
        text: '${entry.key}',
        style: TextStyle(
          color: entry.key == current ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
      painter.layout();
      painter.paint(
        canvas,
        entry.value - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TreePainter oldDelegate) =>
      root != oldDelegate.root ||
      visited != oldDelegate.visited ||
      current != oldDelegate.current;
}

class _TreeSpeed extends StatelessWidget {
  const _TreeSpeed({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });
  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Slider(
        value: value,
        min: .2,
        max: 2,
        divisions: 9,
        label: '${value.toStringAsFixed(1)}x',
        onChanged: enabled ? onChanged : null,
      ),
    ),
  );
}
