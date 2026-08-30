enum DpAlgorithm { fibonacci, knapsack, lcs }

extension DpAlgorithmDetails on DpAlgorithm {
  String get label => switch (this) {
    DpAlgorithm.fibonacci => 'Fibonacci',
    DpAlgorithm.knapsack => '0/1 Knapsack',
    DpAlgorithm.lcs => 'Longest Common Subsequence',
  };

  String get description => switch (this) {
    DpAlgorithm.fibonacci => 'Each number reuses the previous two answers.',
    DpAlgorithm.knapsack =>
      'Each cell chooses the best of taking or skipping an item.',
    DpAlgorithm.lcs =>
      'Each cell stores the best common subsequence length for two prefixes.',
  };
}

class DpStep {
  const DpStep({
    required this.table,
    required this.row,
    required this.column,
    required this.message,
  });
  final List<List<int?>> table;
  final int row;
  final int column;
  final String message;
}

class DpRun {
  const DpRun({
    required this.steps,
    required this.result,
    required this.columnLabels,
    required this.rowLabels,
  });
  final List<DpStep> steps;
  final String result;
  final List<String> columnLabels;
  final List<String> rowLabels;
}

class DpEngine {
  DpRun run(DpAlgorithm algorithm) => switch (algorithm) {
    DpAlgorithm.fibonacci => _fibonacci(),
    DpAlgorithm.knapsack => _knapsack(),
    DpAlgorithm.lcs => _lcs(),
  };

  DpRun _fibonacci() {
    const target = 10;
    final values = List<int?>.filled(target + 1, null);
    values[0] = 0;
    values[1] = 1;
    final steps = <DpStep>[
      DpStep(
        table: [List.of(values)],
        row: 0,
        column: 1,
        message: 'Base cases: F(0) = 0 and F(1) = 1.',
      ),
    ];
    for (var index = 2; index <= target; index++) {
      values[index] = values[index - 1]! + values[index - 2]!;
      steps.add(
        DpStep(
          table: [List.of(values)],
          row: 0,
          column: index,
          message:
              'F($index) = F(${index - 1}) + F(${index - 2}) = ${values[index]}.',
        ),
      );
    }
    return DpRun(
      steps: steps,
      result: 'F(10) = ${values.last}',
      columnLabels: [for (var i = 0; i <= target; i++) '$i'],
      rowLabels: const ['F(n)'],
    );
  }

  DpRun _knapsack() {
    const weights = [2, 3, 4, 5];
    const values = [3, 4, 5, 8];
    const capacity = 8;
    final table = List.generate(
      weights.length + 1,
      (_) => List.filled(capacity + 1, 0),
    );
    final steps = <DpStep>[];
    for (var item = 1; item <= weights.length; item++) {
      for (var space = 0; space <= capacity; space++) {
        final skip = table[item - 1][space];
        final take = weights[item - 1] <= space
            ? values[item - 1] + table[item - 1][space - weights[item - 1]]
            : -1;
        table[item][space] = take > skip ? take : skip;
        steps.add(
          DpStep(
            table: _copy(table),
            row: item,
            column: space,
            message: take < 0
                ? 'Item $item does not fit in capacity $space, so carry $skip forward.'
                : 'Compare skip = $skip with take = $take; store ${table[item][space]}.',
          ),
        );
      }
    }
    return DpRun(
      steps: steps,
      result: 'Maximum value at capacity 8: ${table.last.last}',
      columnLabels: [for (var i = 0; i <= capacity; i++) '$i'],
      rowLabels: const ['0 items', 'Item 1', 'Item 2', 'Item 3', 'Item 4'],
    );
  }

  DpRun _lcs() {
    const first = 'ABCDGH';
    const second = 'AEDFHR';
    final table = List.generate(
      first.length + 1,
      (_) => List.filled(second.length + 1, 0),
    );
    final steps = <DpStep>[];
    for (var row = 1; row <= first.length; row++) {
      for (var column = 1; column <= second.length; column++) {
        if (first[row - 1] == second[column - 1]) {
          table[row][column] = table[row - 1][column - 1] + 1;
          steps.add(
            DpStep(
              table: _copy(table),
              row: row,
              column: column,
              message:
                  '${first[row - 1]} matches ${second[column - 1]}, so take diagonal + 1 = ${table[row][column]}.',
            ),
          );
        } else {
          table[row][column] = table[row - 1][column] > table[row][column - 1]
              ? table[row - 1][column]
              : table[row][column - 1];
          steps.add(
            DpStep(
              table: _copy(table),
              row: row,
              column: column,
              message:
                  '${first[row - 1]} and ${second[column - 1]} differ, so keep the best top/left value ${table[row][column]}.',
            ),
          );
        }
      }
    }
    return DpRun(
      steps: steps,
      result: 'LCS length of $first and $second: ${table.last.last}',
      columnLabels: ['', ...second.split('')],
      rowLabels: ['', ...first.split('')],
    );
  }

  List<List<int?>> _copy(List<List<int>> table) => [
    for (final row in table) List.of(row),
  ];
}
