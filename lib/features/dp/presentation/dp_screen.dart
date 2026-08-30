import 'package:flutter/material.dart';

import '../domain/dp_engine.dart';

class DynamicProgrammingScreen extends StatefulWidget {
  const DynamicProgrammingScreen({super.key});

  @override
  State<DynamicProgrammingScreen> createState() =>
      _DynamicProgrammingScreenState();
}

class _DynamicProgrammingScreenState extends State<DynamicProgrammingScreen> {
  final _engine = DpEngine();
  DpAlgorithm _algorithm = DpAlgorithm.fibonacci;
  DpRun? _runData;
  int _stepIndex = -1;
  bool _running = false;
  double _speed = 1;

  Future<void> _run() async {
    if (_running) return;
    final runData = _engine.run(_algorithm);
    setState(() {
      _runData = runData;
      _stepIndex = 0;
      _running = true;
    });
    for (var index = 1; index < runData.steps.length; index++) {
      await Future<void>.delayed(
        Duration(milliseconds: (420 / _speed).round()),
      );
      if (!mounted) return;
      setState(() => _stepIndex = index);
    }
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final step = _stepIndex >= 0 ? _runData!.steps[_stepIndex] : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Dynamic Programming Lab')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Turn repeated work into stored answers.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text('Each highlighted table cell is a solved subproblem.'),
          const SizedBox(height: 16),
          DropdownButtonFormField<DpAlgorithm>(
            key: ValueKey(_algorithm),
            initialValue: _algorithm,
            decoration: const InputDecoration(
              labelText: 'Problem',
              border: OutlineInputBorder(),
            ),
            items: DpAlgorithm.values
                .map(
                  (algorithm) => DropdownMenuItem(
                    value: algorithm,
                    child: Text(algorithm.label),
                  ),
                )
                .toList(),
            onChanged: _running
                ? null
                : (value) => setState(() {
                    _algorithm = value!;
                    _runData = null;
                    _stepIndex = -1;
                  }),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _running ? null : _run,
                icon: const Icon(Icons.play_arrow),
                label: Text(_running ? 'Running…' : 'Fill DP table'),
              ),
              TextButton.icon(
                onPressed: _running
                    ? null
                    : () => setState(() {
                        _runData = null;
                        _stepIndex = -1;
                      }),
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (step != null) _DpTable(step: step, run: _runData!),
          if (step == null) const _EmptyTable(),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _algorithm.label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(_algorithm.description),
                  const SizedBox(height: 12),
                  Text(
                    'Step: ${_stepIndex < 0 ? 0 : _stepIndex + 1} / ${_runData?.steps.length ?? 0}',
                  ),
                  Text(step?.message ?? 'Select a problem and fill its table.'),
                  if (!_running && _runData != null) ...[
                    const Divider(height: 24),
                    Text(
                      'Final result: ${_runData!.result}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Slider(
                value: _speed,
                min: .2,
                max: 2,
                divisions: 9,
                label: '${_speed.toStringAsFixed(1)}x',
                onChanged: _running
                    ? null
                    : (value) => setState(() => _speed = value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DpTable extends StatelessWidget {
  const _DpTable({required this.step, required this.run});
  final DpStep step;
  final DpRun run;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Table(
      border: TableBorder.all(
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          children: [_cell(''), ...run.columnLabels.map(_cell)],
        ),
        for (var row = 0; row < step.table.length; row++)
          TableRow(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: _cell(run.rowLabels[row]),
              ),
              for (var column = 0; column < step.table[row].length; column++)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: row == step.row && column == step.column
                        ? Colors.amber
                        : null,
                  ),
                  child: _cell('${step.table[row][column] ?? '—'}'),
                ),
            ],
          ),
      ],
    ),
  );

  Widget _cell(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: Text(text, textAlign: TextAlign.center),
  );
}

class _EmptyTable extends StatelessWidget {
  const _EmptyTable();
  @override
  Widget build(BuildContext context) => Container(
    height: 160,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Text('The DP table will appear here.'),
  );
}
