import 'package:flutter/material.dart';

import '../domain/sort_engine.dart';

class SortingScreen extends StatefulWidget {
  const SortingScreen({super.key});

  @override
  State<SortingScreen> createState() => _SortingScreenState();
}

class _SortingScreenState extends State<SortingScreen> {
  final _inputController = TextEditingController(
    text: '64, 34, 25, 12, 22, 11, 90',
  );
  final _engine = SortEngine();
  List<int> _values = [64, 34, 25, 12, 22, 11, 90];
  SortAlgorithm _algorithm = SortAlgorithm.bubble;
  List<SortStep> _steps = const [];
  int _stepIndex = -1;
  bool _running = false;
  double _speed = 1;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_running) return;
    final steps = _engine.run(_values, _algorithm);
    setState(() {
      _steps = steps;
      _stepIndex = 0;
      _running = true;
    });
    for (var index = 1; index < steps.length; index++) {
      await Future<void>.delayed(
        Duration(milliseconds: (650 / _speed).round()),
      );
      if (!mounted) return;
      setState(() => _stepIndex = index);
    }
    if (mounted) setState(() => _running = false);
  }

  void _applyInput() {
    final parsed = _inputController.text
        .split(',')
        .map((value) => int.tryParse(value.trim()))
        .toList();
    if (parsed.isEmpty ||
        parsed.any((value) => value == null) ||
        parsed.length > 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter 1–12 whole numbers separated by commas.'),
        ),
      );
      return;
    }
    setState(() {
      _values = parsed.cast<int>();
      _steps = const [];
      _stepIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = _stepIndex >= 0 ? _steps[_stepIndex] : null;
    final displayed = step?.values ?? _values;
    return Scaffold(
      appBar: AppBar(title: const Text('Sorting Lab')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Compare, move, and order.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text('Watch each algorithm rearrange the same list.'),
          const SizedBox(height: 16),
          _SortBars(
            values: displayed,
            itemIds: step?.itemIds ?? _initialItemIds,
            active: step?.active ?? const {},
            sorted: step?.sorted ?? const {},
            phase: step?.phase ?? SortAnimationPhase.neutral,
            swapIndices: step?.swapIndices,
            duration: Duration(milliseconds: (430 / _speed).round()),
          ),
          if (_algorithm == SortAlgorithm.merge && step != null) ...[
            const SizedBox(height: 12),
            _MergeStage(
              step: step,
              duration: Duration(milliseconds: (430 / _speed).round()),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _inputController,
            enabled: !_running,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Numbers',
              helperText: 'Example: 64, 34, 25, 12',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check),
                onPressed: _running ? null : _applyInput,
              ),
            ),
            onSubmitted: (_) => _applyInput(),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<SortAlgorithm>(
            key: ValueKey(_algorithm),
            initialValue: _algorithm,
            decoration: const InputDecoration(
              labelText: 'Algorithm',
              border: OutlineInputBorder(),
            ),
            items: SortAlgorithm.values
                .map(
                  (algorithm) => DropdownMenuItem(
                    value: algorithm,
                    child: Text(algorithm.label),
                  ),
                )
                .toList(),
            onChanged: _running
                ? null
                : (value) => setState(() => _algorithm = value!),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _running ? null : _run,
                icon: const Icon(Icons.play_arrow),
                label: Text(_running ? 'Running…' : 'Run ${_algorithm.label}'),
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
                    _algorithm.label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _algorithm.complexity,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Step: ${_stepIndex < 0 ? 0 : _stepIndex + 1} / ${_steps.length}',
                  ),
                  Text(step?.message ?? 'Choose an algorithm and press Run.'),
                  if (!_running && _steps.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      'Final sorted list: ${displayed.join(', ')}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SpeedSlider(
            value: _speed,
            enabled: !_running,
            onChanged: (value) => setState(() => _speed = value),
          ),
        ],
      ),
    );
  }

  List<String> get _initialItemIds =>
      List<String>.generate(_values.length, (index) => 'item-$index');
}

class _SortBars extends StatelessWidget {
  const _SortBars({
    required this.values,
    required this.itemIds,
    required this.active,
    required this.sorted,
    required this.phase,
    required this.swapIndices,
    required this.duration,
  });
  final List<int> values;
  final List<String> itemIds;
  final Set<int> active;
  final Set<int> sorted;
  final SortAnimationPhase phase;
  final Set<int>? swapIndices;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final maxValue = values
        .reduce((a, b) => a > b ? a : b)
        .abs()
        .clamp(1, 999999);
    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = constraints.maxWidth / values.length;
        return SizedBox(
          height: 270,
          child: Stack(
            children: [
              for (var index = 0; index < values.length; index++)
                AnimatedPositioned(
                  key: ValueKey(itemIds[index]),
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  left: index * slotWidth + 3,
                  width: slotWidth - 6,
                  top: _swapOffset(index),
                  height: 240,
                  child: _AnimatedBar(
                    value: values[index],
                    index: index,
                    maxValue: maxValue,
                    color: sorted.contains(index)
                        ? Colors.green
                        : active.contains(index)
                        ? Colors.orange
                        : Colors.blue,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  double _swapOffset(int index) {
    if (phase != SortAnimationPhase.swap ||
        swapIndices?.contains(index) != true) {
      return 15;
    }
    final first = swapIndices!.reduce((a, b) => a < b ? a : b);
    return index == first ? 32 : 0;
  }
}

class _AnimatedBar extends StatelessWidget {
  const _AnimatedBar({
    required this.value,
    required this.index,
    required this.maxValue,
    required this.color,
  });

  final int value;
  final int index;
  final num maxValue;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 175 * (value.abs() / maxValue),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text('$index'),
    ],
  );
}

class _MergeStage extends StatelessWidget {
  const _MergeStage({required this.step, required this.duration});

  final SortStep step;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final isDivide = step.phase == SortAnimationPhase.split;
    final isMerge = step.phase == SortAnimationPhase.merge;
    final range =
        step.mergeRange ??
        (step.leftRange == null
            ? SortRange(0, step.values.length - 1)
            : SortRange(step.leftRange!.start, step.rightRange!.end));
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isDivide
                  ? 'Divide the array'
                  : isMerge
                  ? 'Merge sorted subarrays'
                  : 'Working array',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              isDivide
                  ? 'The highlighted range separates into two arrays.'
                  : isMerge
                  ? 'The two arrays move back into one ordered range.'
                  : 'Each number keeps its identity as the array is divided and rebuilt.',
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemCount = range.end - range.start + 1;
                final cellWidth = ((constraints.maxWidth - 42) / itemCount)
                    .clamp(24.0, 56.0)
                    .toDouble();
                return SizedBox(
                  height: 124,
                  child: Stack(
                    children: [
                      for (var index = range.start; index <= range.end; index++)
                        AnimatedPositioned(
                          key: ValueKey('merge-${step.itemIds[index]}'),
                          duration: duration,
                          curve: Curves.easeInOutCubic,
                          left: _leftFor(index, range, cellWidth, isDivide),
                          top: _topFor(index, isDivide),
                          width: cellWidth - 6,
                          height: 38,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color:
                                  step.leftRange == null ||
                                      index <= step.leftRange!.end
                                  ? Colors.pink.shade300
                                  : Colors.teal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${step.values[index]}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (isDivide) ...[
                        const Positioned(left: 0, top: 0, child: Text('Left')),
                        const Positioned(
                          left: 0,
                          top: 66,
                          child: Text('Right'),
                        ),
                      ],
                      if (isMerge)
                        const Positioned(
                          left: 0,
                          bottom: 0,
                          child: Text('Merged range'),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  double _leftFor(int index, SortRange range, double cellWidth, bool isDivide) {
    if (!isDivide) return (index - range.start) * cellWidth + 42;
    final isLeft = index <= step.leftRange!.end;
    final start = isLeft ? step.leftRange!.start : step.rightRange!.start;
    return (index - start) * cellWidth + 42;
  }

  double _topFor(int index, bool isDivide) {
    if (!isDivide) return 42;
    return index <= step.leftRange!.end ? 18 : 80;
  }
}

class _SpeedSlider extends StatelessWidget {
  const _SpeedSlider({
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
            value: value,
            min: 0.2,
            max: 2,
            divisions: 9,
            label: '${value.toStringAsFixed(1)}x',
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    ),
  );
}
