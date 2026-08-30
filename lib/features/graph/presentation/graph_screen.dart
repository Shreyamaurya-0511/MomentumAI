import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/graph_models.dart';
import '../widgets/graph_canvas.dart';
import '../widgets/node_legend.dart';
import 'bloc/graph_bloc.dart';

class GraphScreen extends StatelessWidget {
  const GraphScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => GraphBloc(), child: const _GraphView());
}

class _GraphView extends StatefulWidget {
  const _GraphView();

  @override
  State<_GraphView> createState() => _GraphViewState();
}

class _GraphViewState extends State<_GraphView> {
  Timer? _animationTimer;
  bool _editing = false;
  bool _connecting = false;
  String? _connectFrom;
  String? _selectedNodeId;
  double _animationSpeed = 1.0;

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  void _syncAnimation(GraphState state) {
    if (!state.isRunning) {
      _animationTimer?.cancel();
      _animationTimer = null;
      return;
    }
    _animationTimer?.cancel();
    _animationTimer = Timer(
      Duration(milliseconds: (850 / _animationSpeed).round()),
      () {
        _animationTimer = null;
        if (mounted) context.read<GraphBloc>().add(const GraphStepAdvanced());
      },
    );
  }

  Future<void> _handleVertexTap(String id) async {
    if (!_connecting) {
      setState(() => _selectedNodeId = _selectedNodeId == id ? null : id);
      return;
    }
    if (_connectFrom == null) {
      setState(() => _connectFrom = id);
      return;
    }
    if (_connectFrom == id) {
      setState(() => _connectFrom = null);
      return;
    }
    final from = _connectFrom!;
    setState(() => _connectFrom = null);
    final controller = TextEditingController(text: '1');
    final weight = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Connect $from and $id'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Edge weight',
            helperText: 'Negative weights work with Bellman-Ford.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, int.tryParse(controller.text)),
            child: const Text('Add edge'),
          ),
        ],
      ),
    );
    if (!mounted || weight == null) return;
    context.read<GraphBloc>().add(
      GraphEdgeAdded(from: from, to: id, weight: weight),
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<GraphBloc, GraphState>(
    listenWhen: (previous, current) =>
        previous.isRunning != current.isRunning ||
        previous.stepIndex != current.stepIndex ||
        previous.message != current.message,
    listener: (context, state) {
      _syncAnimation(state);
      if (state.message != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.message!)));
      }
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Graph Lab')),
      body: BlocBuilder<GraphBloc, GraphState>(
        builder: (context, state) {
          final bloc = context.read<GraphBloc>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Create, run, understand.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              const Text('Edit your graph, then animate every algorithm step.'),
              const SizedBox(height: 16),
              GraphCanvas(
                graph: state.graph,
                step: state.currentStep,
                start: state.start,
                directed: state.algorithm.usesDirectedEdges,
                selectedVertexId: _selectedNodeId,
                editing: _editing && !state.isRunning,
                connecting: _connecting,
                onVertexAdded: (position) =>
                    bloc.add(GraphVertexAdded(position)),
                onVertexMoved: (id, position) =>
                    bloc.add(GraphVertexMoved(id, position)),
                onVertexTapped: _handleVertexTap,
              ),
              const SizedBox(height: 12),
              const NodeLegend(),
              const SizedBox(height: 16),
              _Controls(
                state: state,
                editing: _editing,
                connecting: _connecting,
                selectedNodeId: _selectedNodeId,
                onAlgorithmChanged: (algorithm) =>
                    bloc.add(GraphAlgorithmChanged(algorithm)),
                onStartChanged: (start) => bloc.add(GraphStartChanged(start)),
                onDestinationChanged: (destination) =>
                    bloc.add(GraphDestinationChanged(destination)),
                onEditChanged: (value) => setState(() {
                  _editing = value;
                  if (!value) {
                    _connecting = false;
                    _connectFrom = null;
                    _selectedNodeId = null;
                  }
                }),
                onConnectChanged: () => setState(() {
                  _connecting = !_connecting;
                  _connectFrom = null;
                  _selectedNodeId = null;
                }),
                onRun: () => bloc.add(const GraphRunRequested()),
                onReset: () => bloc.add(const GraphResetRequested()),
                onEdgeRemoved: (edge) => bloc.add(GraphEdgeRemoved(edge)),
                onNodeRemoved: () {
                  final nodeId = _selectedNodeId;
                  if (nodeId == null) return;
                  setState(() => _selectedNodeId = null);
                  bloc.add(GraphVertexRemoved(nodeId));
                },
              ),
              const SizedBox(height: 12),
              _AnimationSpeedControl(
                speed: _animationSpeed,
                enabled: !state.isRunning,
                onChanged: (speed) => setState(() => _animationSpeed = speed),
              ),
              const SizedBox(height: 16),
              _AlgorithmInfo(state: state),
            ],
          );
        },
      ),
    ),
  );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.state,
    required this.editing,
    required this.connecting,
    required this.selectedNodeId,
    required this.onAlgorithmChanged,
    required this.onStartChanged,
    required this.onDestinationChanged,
    required this.onEditChanged,
    required this.onConnectChanged,
    required this.onRun,
    required this.onReset,
    required this.onEdgeRemoved,
    required this.onNodeRemoved,
  });

  final GraphState state;
  final bool editing;
  final bool connecting;
  final String? selectedNodeId;
  final ValueChanged<GraphAlgorithm> onAlgorithmChanged;
  final ValueChanged<String> onStartChanged;
  final ValueChanged<String> onDestinationChanged;
  final ValueChanged<bool> onEditChanged;
  final VoidCallback onConnectChanged;
  final VoidCallback onRun;
  final VoidCallback onReset;
  final ValueChanged<GraphEdge> onEdgeRemoved;
  final VoidCallback onNodeRemoved;

  @override
  Widget build(BuildContext context) {
    final disabled = state.isRunning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<GraphAlgorithm>(
          key: ValueKey('algorithm-${state.algorithm}'),
          initialValue: state.algorithm,
          decoration: const InputDecoration(
            labelText: 'Algorithm',
            border: OutlineInputBorder(),
          ),
          items: GraphAlgorithm.values
              .map(
                (algorithm) => DropdownMenuItem(
                  value: algorithm,
                  child: Text(algorithm.label),
                ),
              )
              .toList(),
          onChanged: disabled
              ? null
              : (value) => value == null ? null : onAlgorithmChanged(value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey('start-${state.start}'),
          initialValue: state.start,
          decoration: const InputDecoration(
            labelText: 'Starting node',
            border: OutlineInputBorder(),
          ),
          items: state.graph.vertices
              .map(
                (vertex) =>
                    DropdownMenuItem(value: vertex.id, child: Text(vertex.id)),
              )
              .toList(),
          onChanged: disabled
              ? null
              : (value) => value == null ? null : onStartChanged(value),
        ),
        if (state.algorithm.supportsDestination) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('destination-${state.destination}'),
            initialValue: state.destination,
            decoration: const InputDecoration(
              labelText: 'Destination node',
              border: OutlineInputBorder(),
            ),
            items: state.graph.vertices
                .map(
                  (vertex) => DropdownMenuItem(
                    value: vertex.id,
                    child: Text(vertex.id),
                  ),
                )
                .toList(),
            onChanged: disabled
                ? null
                : (value) => value == null ? null : onDestinationChanged(value),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: disabled ? null : () => onEditChanged(!editing),
              icon: Icon(editing ? Icons.done : Icons.edit_outlined),
              label: Text(editing ? 'Done editing' : 'Edit graph'),
            ),
            OutlinedButton.icon(
              onPressed: disabled || !editing ? null : onConnectChanged,
              icon: Icon(connecting ? Icons.close : Icons.add_link),
              label: Text(connecting ? 'Cancel connection' : 'Connect nodes'),
            ),
            if (editing && selectedNodeId != null)
              OutlinedButton.icon(
                onPressed: disabled ? null : onNodeRemoved,
                icon: const Icon(Icons.delete_outline),
                label: Text('Delete node $selectedNodeId'),
              ),
            FilledButton.icon(
              onPressed: disabled ? null : onRun,
              icon: Icon(disabled ? Icons.hourglass_top : Icons.play_arrow),
              label: Text(
                disabled ? 'Running…' : 'Run ${state.algorithm.shortLabel}',
              ),
            ),
            TextButton.icon(
              onPressed: disabled ? null : onReset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ],
        ),
        if (editing) ...[
          const SizedBox(height: 16),
          const Text(
            'Tap empty space to place a node. Tap a node to select it; drag it to reposition.',
          ),
        ],
        if (editing && state.graph.edges.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Edges', style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: 6,
            children: state.graph.edges
                .map(
                  (edge) => InputChip(
                    label: Text('${edge.from} — ${edge.weight} — ${edge.to}'),
                    onDeleted: disabled ? null : () => onEdgeRemoved(edge),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _AnimationSpeedControl extends StatelessWidget {
  const _AnimationSpeedControl({
    required this.speed,
    required this.enabled,
    required this.onChanged,
  });

  final double speed;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Slow'),
              Text(
                'Animation speed',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Fast'),
            ],
          ),
          Slider(
            value: speed,
            min: 0.2,
            max: 2.0,
            divisions: 9,
            label: '${speed.toStringAsFixed(1)}x',
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    ),
  );
}

class _AlgorithmInfo extends StatelessWidget {
  const _AlgorithmInfo({required this.state});
  final GraphState state;

  @override
  Widget build(BuildContext context) {
    final step = state.currentStep;
    final distances = step?.distances.isNotEmpty == true
        ? step!.distances.entries
              .map(
                (entry) =>
                    '${entry.key}: ${entry.value >= (1 << 30) ? '∞' : entry.value}',
              )
              .join('   ')
        : null;
    final matrix = step?.distanceMatrix.isNotEmpty == true
        ? step!.distanceMatrix
        : null;
    final path = state.algorithm.supportsDestination
        ? _path(step?.previous ?? const {}, state.start, state.destination)
        : const <String>[];
    final finalStep = !state.isRunning && state.steps.isNotEmpty
        ? state.steps.last
        : null;
    final frontierLabel = switch (state.algorithm) {
      GraphAlgorithm.dfs => 'Stack',
      GraphAlgorithm.topologicalSort => 'Available nodes',
      GraphAlgorithm.floydWarshall => 'Pair',
      _ => 'Queue / frontier',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.algorithm.label,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(state.algorithm.description),
            const SizedBox(height: 10),
            Text(
              state.algorithm.complexity,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const Divider(height: 24),
            Text(
              'Step: ${state.stepIndex < 0 ? 0 : state.stepIndex + 1} / ${state.steps.length}',
            ),
            Text('Current node: ${step?.current ?? '—'}'),
            Text(
              '$frontierLabel: ${step?.frontier.isNotEmpty == true ? step!.frontier.join(', ') : '—'}',
            ),
            if (step?.pass != null) Text('Relaxation pass: ${step!.pass}'),
            if (step?.totalWeight != null)
              Text('MST total weight: ${step!.totalWeight}'),
            if (distances != null) ...[
              const SizedBox(height: 8),
              Text('Distances: $distances'),
            ],
            if (path.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Shortest path to ${state.destination}: ${path.join(' → ')}',
              ),
            ],
            if (step?.status != null) ...[
              const SizedBox(height: 8),
              Text(
                step!.status!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            if (matrix != null) ...[
              const SizedBox(height: 8),
              const Text(
                'Distance matrix',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              _matrixTable(context, matrix),
            ],
            if (finalStep != null) ...[
              const Divider(height: 28),
              Text(
                'Final result',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              ..._finalResult(context, finalStep),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _finalResult(BuildContext context, GraphStep finalStep) {
    switch (state.algorithm) {
      case GraphAlgorithm.bfs:
      case GraphAlgorithm.dfs:
      case GraphAlgorithm.topologicalSort:
        final order = state.steps
            .map((step) => step.current)
            .where(
              (node) => state.graph.vertices.any((vertex) => vertex.id == node),
            )
            .toList();
        final label = state.algorithm == GraphAlgorithm.topologicalSort
            ? 'Topological order'
            : 'Traversal order';
        return [Text('$label: ${order.join(' → ')}')];
      case GraphAlgorithm.dijkstra:
      case GraphAlgorithm.bellmanFord:
        if (finalStep.status?.contains('Negative cycle') ?? false) {
          return [
            Text(
              finalStep.status!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ];
        }
        final resultPath = _path(
          finalStep.previous,
          state.start,
          state.destination,
        );
        final distance = finalStep.distances[state.destination];
        final distanceText = distance == null || distance >= (1 << 30)
            ? 'unreachable'
            : '$distance';
        return [
          Text(
            'Shortest path: ${resultPath.isEmpty ? 'No path found' : resultPath.join(' → ')}',
          ),
          Text('Final distance to ${state.destination}: $distanceText'),
        ];
      case GraphAlgorithm.floydWarshall:
        return [
          const Text('All-pairs shortest-path matrix finalized.'),
          if (finalStep.distanceMatrix.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _matrixTable(context, finalStep.distanceMatrix),
            ),
        ];
      case GraphAlgorithm.prim:
      case GraphAlgorithm.kruskal:
        final edges = finalStep.highlightedEdges.toList()..sort();
        return [
          Text(
            'MST edges: ${edges.isEmpty ? 'No spanning tree found' : edges.join(', ')}',
          ),
          Text('Final MST weight: ${finalStep.totalWeight ?? 0}'),
        ];
    }
  }

  List<String> _path(
    Map<String, String?> previous,
    String start,
    String destination,
  ) {
    if (previous.isEmpty) return const [];
    final path = <String>[];
    String? current = destination;
    while (current != null) {
      path.add(current);
      if (current == start) return path.reversed.toList();
      current = previous[current];
    }
    return const [];
  }

  Widget _matrixTable(
    BuildContext context,
    Map<String, Map<String, int>> matrix,
  ) {
    final labels = state.graph.vertices.map((vertex) => vertex.id).toList();
    final headerStyle = TextStyle(
      color: Theme.of(context).colorScheme.onPrimaryContainer,
      fontWeight: FontWeight.bold,
    );
    final cellStyle = const TextStyle(
      fontFeatures: [FontFeature.tabularFigures()],
    );
    Widget cell(String value, {bool header = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: header ? headerStyle : cellStyle,
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            children: [
              cell('From / To', header: true),
              ...labels.map((label) => cell(label, header: true)),
            ],
          ),
          for (final from in labels)
            TableRow(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: cell(from, header: true),
                ),
                ...labels.map((to) {
                  final distance = matrix[from]?[to] ?? (1 << 30);
                  return cell(distance >= (1 << 30) ? '∞' : '$distance');
                }),
              ],
            ),
        ],
      ),
    );
  }
}
