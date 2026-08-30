import 'package:algovisionapp/features/dp/domain/dp_engine.dart';
import 'package:algovisionapp/features/graph/domain/graph_algorithm_engine.dart';
import 'package:algovisionapp/features/graph/domain/graph_models.dart';
import 'package:algovisionapp/main.dart';
import 'package:algovisionapp/features/sorting/domain/sort_engine.dart';
import 'package:algovisionapp/features/tree/domain/tree_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the learning home screen', (tester) async {
    await tester.pumpWidget(const AlgoVisionApp());
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('AlgoVision'), findsOneWidget);
    expect(find.text('Graph Algorithms'), findsOneWidget);
    expect(find.text('Sorting'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    expect(find.text('Dynamic Programming'), findsOneWidget);
  });

  test('BFS visits the example graph from A', () {
    final steps = GraphAlgorithmEngine().run(
      graph: GraphData.example(),
      algorithm: GraphAlgorithm.bfs,
      start: 'A',
    );

    expect(steps.map((step) => step.current), ['A', 'B', 'C', 'D', 'E']);
  });

  test('Dijkstra records the minimum distance to E', () {
    final steps = GraphAlgorithmEngine().run(
      graph: GraphData.example(),
      algorithm: GraphAlgorithm.dijkstra,
      start: 'A',
    );

    expect(steps.last.distances['E'], 10);
  });

  test('every graph algorithm produces visualisation steps', () {
    final engine = GraphAlgorithmEngine();
    final graph = GraphData.example();

    for (final algorithm in GraphAlgorithm.values) {
      final steps = engine.run(graph: graph, algorithm: algorithm, start: 'A');

      expect(
        steps,
        isNotEmpty,
        reason: '${algorithm.shortLabel} should produce steps',
      );
    }
  });

  test('MST algorithms report their final weight and edges', () {
    final engine = GraphAlgorithmEngine();
    final graph = GraphData.example();

    for (final algorithm in [GraphAlgorithm.prim, GraphAlgorithm.kruskal]) {
      final result = engine
          .run(graph: graph, algorithm: algorithm, start: 'A')
          .last;

      expect(result.totalWeight, 10);
      expect(result.highlightedEdges, hasLength(4));
    }
  });

  test('every sorting engine orders the list', () {
    const input = [7, 2, 9, 1, 5];
    final engine = SortEngine();

    for (final algorithm in SortAlgorithm.values) {
      expect(engine.run(input, algorithm).last.values, [1, 2, 5, 7, 9]);
    }
  });

  test('BST inorder traversal returns values in sorted order', () {
    final engine = TreeEngine();
    final root = engine.build([50, 30, 70, 20, 40, 60, 80]);

    expect(engine.traverse(root, TreeTraversal.inorder).last.visited, [
      20,
      30,
      40,
      50,
      60,
      70,
      80,
    ]);
  });

  test('DP labs produce expected answers', () {
    final engine = DpEngine();

    final fibonacci = engine.run(DpAlgorithm.fibonacci);
    expect(fibonacci.result, 'F(10) = 55');
    expect(
      fibonacci.steps.every(
        (step) => step.table.every(
          (row) => row.length == fibonacci.columnLabels.length,
        ),
      ),
      isTrue,
      reason: 'Every Fibonacci step must keep a rectangular table.',
    );
    expect(
      engine.run(DpAlgorithm.knapsack).result,
      'Maximum value at capacity 8: 12',
    );
    expect(
      engine.run(DpAlgorithm.lcs).result,
      'LCS length of ABCDGH and AEDFHR: 3',
    );
  });
}
