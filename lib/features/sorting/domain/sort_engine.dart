enum SortAlgorithm { bubble, merge, quick, heap }

extension SortAlgorithmDetails on SortAlgorithm {
  String get label => switch (this) {
    SortAlgorithm.bubble => 'Bubble sort',
    SortAlgorithm.merge => 'Merge sort',
    SortAlgorithm.quick => 'Quick sort',
    SortAlgorithm.heap => 'Heap sort',
  };

  String get complexity => switch (this) {
    SortAlgorithm.bubble => 'Time O(n²)  •  Space O(1)',
    SortAlgorithm.merge => 'Time O(n log n)  •  Space O(n)',
    SortAlgorithm.quick => 'Average O(n log n)  •  Space O(log n)',
    SortAlgorithm.heap => 'Time O(n log n)  •  Space O(1)',
  };
}

enum SortAnimationPhase { neutral, compare, swap, split, merge, complete }

class SortRange {
  const SortRange(this.start, this.end);

  final int start;
  final int end;
}

/// [itemIds] stay with their number while it moves, allowing the UI to
/// animate the same bar between positions instead of redrawing a new bar.
class SortStep {
  const SortStep({
    required this.values,
    required this.itemIds,
    required this.message,
    this.active = const {},
    this.sorted = const {},
    this.phase = SortAnimationPhase.neutral,
    this.swapIndices,
    this.leftRange,
    this.rightRange,
    this.mergeRange,
  });

  final List<int> values;
  final List<String> itemIds;
  final String message;
  final Set<int> active;
  final Set<int> sorted;
  final SortAnimationPhase phase;
  final Set<int>? swapIndices;
  final SortRange? leftRange;
  final SortRange? rightRange;
  final SortRange? mergeRange;
}

class _SortItem {
  const _SortItem(this.id, this.value);

  final String id;
  final int value;
}

class SortEngine {
  List<SortStep> run(List<int> input, SortAlgorithm algorithm) {
    final items = List<_SortItem>.generate(
      input.length,
      (index) => _SortItem('item-$index', input[index]),
    );
    return switch (algorithm) {
      SortAlgorithm.bubble => _bubble(items),
      SortAlgorithm.merge => _merge(items),
      SortAlgorithm.quick => _quick(items),
      SortAlgorithm.heap => _heap(items),
    };
  }

  SortStep _step(
    List<_SortItem> items,
    String message, {
    Set<int> active = const {},
    Set<int> sorted = const {},
    SortAnimationPhase phase = SortAnimationPhase.neutral,
    Set<int>? swapIndices,
    SortRange? leftRange,
    SortRange? rightRange,
    SortRange? mergeRange,
  }) => SortStep(
    values: items.map((item) => item.value).toList(growable: false),
    itemIds: items.map((item) => item.id).toList(growable: false),
    message: message,
    active: Set.of(active),
    sorted: Set.of(sorted),
    phase: phase,
    swapIndices: swapIndices == null ? null : Set.of(swapIndices),
    leftRange: leftRange,
    rightRange: rightRange,
    mergeRange: mergeRange,
  );

  void _swap(List<_SortItem> items, int first, int second) {
    final item = items[first];
    items[first] = items[second];
    items[second] = item;
  }

  List<SortStep> _bubble(List<_SortItem> items) {
    final steps = <SortStep>[_step(items, 'Start with the original list.')];
    final sorted = <int>{};
    for (var end = items.length - 1; end > 0; end--) {
      for (var index = 0; index < end; index++) {
        final left = items[index].value;
        final right = items[index + 1].value;
        if (left > right) {
          _swap(items, index, index + 1);
          steps.add(
            _step(
              items,
              'Swap $left and $right; $left moves one position to the right.',
              active: {index, index + 1},
              sorted: sorted,
              phase: SortAnimationPhase.swap,
              swapIndices: {index, index + 1},
            ),
          );
        } else {
          steps.add(
            _step(
              items,
              '$left ≤ $right, so this pair stays in order.',
              active: {index, index + 1},
              sorted: sorted,
              phase: SortAnimationPhase.compare,
            ),
          );
        }
      }
      sorted.add(end);
      steps.add(
        _step(
          items,
          'Index $end is now fixed in its final position.',
          sorted: sorted,
        ),
      );
    }
    if (items.isNotEmpty) sorted.add(0);
    steps.add(
      _step(
        items,
        'Sorting complete.',
        sorted: sorted,
        phase: SortAnimationPhase.complete,
      ),
    );
    return steps;
  }

  List<SortStep> _merge(List<_SortItem> items) {
    final steps = <SortStep>[_step(items, 'Start with the complete array.')];

    void mergeSort(int left, int right) {
      if (left >= right) return;
      final middle = (left + right) ~/ 2;
      steps.add(
        _step(
          items,
          'Divide range $left–$right into $left–$middle and ${middle + 1}–$right.',
          active: {for (var index = left; index <= right; index++) index},
          phase: SortAnimationPhase.split,
          leftRange: SortRange(left, middle),
          rightRange: SortRange(middle + 1, right),
        ),
      );
      mergeSort(left, middle);
      mergeSort(middle + 1, right);

      final merged = <_SortItem>[];
      var first = left;
      var second = middle + 1;
      while (first <= middle && second <= right) {
        if (items[first].value <= items[second].value) {
          merged.add(items[first++]);
        } else {
          merged.add(items[second++]);
        }
      }
      merged.addAll(items.sublist(first, middle + 1));
      merged.addAll(items.sublist(second, right + 1));
      for (var index = left; index <= right; index++) {
        items[index] = merged[index - left];
      }
      steps.add(
        _step(
          items,
          'Merge the two sorted ranges back into range $left–$right.',
          active: {for (var index = left; index <= right; index++) index},
          phase: SortAnimationPhase.merge,
          leftRange: SortRange(left, middle),
          rightRange: SortRange(middle + 1, right),
          mergeRange: SortRange(left, right),
        ),
      );
    }

    mergeSort(0, items.length - 1);
    steps.add(
      _step(
        items,
        'All ranges are merged in sorted order.',
        sorted: {for (var index = 0; index < items.length; index++) index},
        phase: SortAnimationPhase.complete,
      ),
    );
    return steps;
  }

  List<SortStep> _quick(List<_SortItem> items) {
    final steps = <SortStep>[
      _step(items, 'Partition each range around a pivot.'),
    ];
    final sorted = <int>{};
    int partition(int low, int high) {
      final pivot = items[high].value;
      var smaller = low;
      for (var index = low; index < high; index++) {
        final value = items[index].value;
        if (value <= pivot) {
          if (smaller != index) {
            final other = items[smaller].value;
            _swap(items, smaller, index);
            steps.add(
              _step(
                items,
                '$value belongs before pivot $pivot, so swap it with $other.',
                active: {smaller, index, high},
                sorted: sorted,
                phase: SortAnimationPhase.swap,
                swapIndices: {smaller, index},
              ),
            );
          } else {
            steps.add(
              _step(
                items,
                '$value belongs before pivot $pivot.',
                active: {index, high},
                sorted: sorted,
                phase: SortAnimationPhase.compare,
              ),
            );
          }
          smaller++;
        } else {
          steps.add(
            _step(
              items,
              '$value stays after pivot $pivot for now.',
              active: {index, high},
              sorted: sorted,
              phase: SortAnimationPhase.compare,
            ),
          );
        }
      }
      if (smaller != high) {
        final replaced = items[smaller].value;
        _swap(items, smaller, high);
        steps.add(
          _step(
            items,
            'Swap pivot $pivot with $replaced to place the pivot at index $smaller.',
            active: {smaller, high},
            sorted: sorted,
            phase: SortAnimationPhase.swap,
            swapIndices: {smaller, high},
          ),
        );
      }
      sorted.add(smaller);
      steps.add(
        _step(
          items,
          'Pivot $pivot is now fixed at index $smaller.',
          active: {smaller},
          sorted: sorted,
        ),
      );
      return smaller;
    }

    void quickSort(int low, int high) {
      if (low > high) return;
      if (low == high) {
        sorted.add(low);
        return;
      }
      final pivot = partition(low, high);
      quickSort(low, pivot - 1);
      quickSort(pivot + 1, high);
    }

    quickSort(0, items.length - 1);
    steps.add(
      _step(
        items,
        'Sorting complete.',
        sorted: {for (var index = 0; index < items.length; index++) index},
        phase: SortAnimationPhase.complete,
      ),
    );
    return steps;
  }

  List<SortStep> _heap(List<_SortItem> items) {
    final steps = <SortStep>[
      _step(items, 'Build a max heap, then repeatedly extract its root.'),
    ];
    final sorted = <int>{};
    void heapify(int size, int root) {
      var largest = root;
      final left = root * 2 + 1;
      final right = root * 2 + 2;
      if (left < size && items[left].value > items[largest].value) {
        largest = left;
      }
      if (right < size && items[right].value > items[largest].value) {
        largest = right;
      }
      if (largest != root) {
        final rootValue = items[root].value;
        final childValue = items[largest].value;
        _swap(items, root, largest);
        steps.add(
          _step(
            items,
            'Swap $rootValue and $childValue to restore the max heap.',
            active: {root, largest},
            sorted: sorted,
            phase: SortAnimationPhase.swap,
            swapIndices: {root, largest},
          ),
        );
        heapify(size, largest);
      }
    }

    for (var root = items.length ~/ 2 - 1; root >= 0; root--) {
      heapify(items.length, root);
    }
    if (items.isNotEmpty) {
      steps.add(
        _step(items, 'The largest value is at the heap root.', active: {0}),
      );
    }
    for (var end = items.length - 1; end > 0; end--) {
      final largest = items[0].value;
      final last = items[end].value;
      _swap(items, 0, end);
      sorted.add(end);
      steps.add(
        _step(
          items,
          'Swap heap root $largest with $last; $largest is final at index $end.',
          active: {0, end},
          sorted: sorted,
          phase: SortAnimationPhase.swap,
          swapIndices: {0, end},
        ),
      );
      heapify(end, 0);
    }
    if (items.isNotEmpty) sorted.add(0);
    steps.add(
      _step(
        items,
        'Sorting complete.',
        sorted: sorted,
        phase: SortAnimationPhase.complete,
      ),
    );
    return steps;
  }
}
