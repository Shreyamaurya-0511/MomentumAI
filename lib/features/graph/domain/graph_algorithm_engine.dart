import 'graph_models.dart';

class GraphAlgorithmEngine {
  static const infinity = 1 << 30;

  List<GraphStep> run({
    required GraphData graph,
    required GraphAlgorithm algorithm,
    required String start,
  }) => switch (algorithm) {
    GraphAlgorithm.bfs => _bfs(graph, start),
    GraphAlgorithm.dfs => _dfs(graph, start),
    GraphAlgorithm.dijkstra => _dijkstra(graph, start),
    GraphAlgorithm.bellmanFord => _bellmanFord(graph, start),
    GraphAlgorithm.floydWarshall => _floydWarshall(graph),
    GraphAlgorithm.prim => _prim(graph, start),
    GraphAlgorithm.kruskal => _kruskal(graph),
    GraphAlgorithm.topologicalSort => _topologicalSort(graph),
  };

  Map<String, List<GraphEdge>> _undirectedAdjacency(GraphData graph) {
    final adjacency = {
      for (final vertex in graph.vertices) vertex.id: <GraphEdge>[],
    };
    for (final edge in graph.edges) {
      adjacency[edge.from]?.add(edge);
      adjacency[edge.to]?.add(
        GraphEdge(from: edge.to, to: edge.from, weight: edge.weight),
      );
    }
    return adjacency;
  }

  List<GraphStep> _bfs(GraphData graph, String start) {
    final adjacency = _undirectedAdjacency(graph);
    final queue = <String>[start];
    final visited = <String>{start};
    final steps = <GraphStep>[];
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      for (final edge in adjacency[current] ?? const <GraphEdge>[]) {
        if (visited.add(edge.to)) queue.add(edge.to);
      }
      steps.add(
        GraphStep(
          current: current,
          frontier: List.of(queue),
          visited: Set.of(visited),
          distances: const {},
        ),
      );
    }
    return steps;
  }

  List<GraphStep> _dfs(GraphData graph, String start) {
    final adjacency = _undirectedAdjacency(graph);
    final stack = <String>[start];
    final discovered = <String>{start};
    final visited = <String>{};
    final steps = <GraphStep>[];
    while (stack.isNotEmpty) {
      final current = stack.removeLast();
      visited.add(current);
      for (final edge in (adjacency[current] ?? const <GraphEdge>[]).reversed) {
        if (discovered.add(edge.to)) stack.add(edge.to);
      }
      steps.add(
        GraphStep(
          current: current,
          frontier: List.of(stack.reversed),
          visited: Set.of(visited),
          distances: const {},
        ),
      );
    }
    return steps;
  }

  List<GraphStep> _dijkstra(GraphData graph, String start) {
    final adjacency = _undirectedAdjacency(graph);
    final distance = _initialDistances(graph, start);
    final previous = _initialPrevious(graph);
    final settled = <String>{};
    final steps = <GraphStep>[];
    while (settled.length < graph.vertices.length) {
      final candidates =
          graph.vertices
              .where((vertex) => !settled.contains(vertex.id))
              .toList()
            ..sort((a, b) => distance[a.id]!.compareTo(distance[b.id]!));
      if (candidates.isEmpty || distance[candidates.first.id] == infinity) {
        break;
      }
      final current = candidates.first.id;
      settled.add(current);
      var updated = false;
      for (final edge in adjacency[current] ?? const <GraphEdge>[]) {
        if (settled.contains(edge.to)) continue;
        final candidate = (distance[current]! + edge.weight).toInt();
        if (candidate < distance[edge.to]!) {
          distance[edge.to] = candidate;
          previous[edge.to] = current;
          updated = true;
          steps.add(
            _step(
              current: current,
              frontier: candidates.skip(1).map((vertex) => vertex.id).toList(),
              visited: settled,
              distances: distance,
              previous: previous,
              activeEdge: edge,
            ),
          );
        }
      }
      if (!updated) {
        steps.add(
          _step(
            current: current,
            frontier: candidates.skip(1).map((vertex) => vertex.id).toList(),
            visited: settled,
            distances: distance,
            previous: previous,
          ),
        );
      }
    }
    return steps;
  }

  List<GraphStep> _bellmanFord(GraphData graph, String start) {
    final distance = _initialDistances(graph, start);
    final previous = _initialPrevious(graph);
    final steps = <GraphStep>[];
    for (var pass = 1; pass < graph.vertices.length; pass++) {
      var changed = false;
      for (final edge in graph.edges) {
        if (distance[edge.from] == infinity) continue;
        final candidate = (distance[edge.from]! + edge.weight).toInt();
        if (candidate < distance[edge.to]!) {
          distance[edge.to] = candidate;
          previous[edge.to] = edge.from;
          changed = true;
          steps.add(
            _step(
              current: edge.to,
              frontier: const [],
              visited: distance.entries
                  .where((entry) => entry.value < infinity)
                  .map((entry) => entry.key)
                  .toSet(),
              distances: distance,
              previous: previous,
              activeEdge: edge,
              pass: pass,
            ),
          );
        }
      }
      if (!changed) break;
    }
    final hasNegativeCycle = graph.edges.any(
      (edge) =>
          distance[edge.from] != infinity &&
          (distance[edge.from]! + edge.weight) < distance[edge.to]!,
    );
    if (hasNegativeCycle) {
      steps.add(
        _step(
          current: '—',
          frontier: const [],
          visited: const {},
          distances: distance,
          previous: previous,
          status: 'Negative cycle detected: shortest paths are undefined.',
        ),
      );
    }
    return steps;
  }

  List<GraphStep> _floydWarshall(GraphData graph) {
    final labels = graph.vertices.map((vertex) => vertex.id).toList();
    final Map<String, Map<String, int>> matrix = {
      for (final from in labels)
        from: {for (final to in labels) to: from == to ? 0 : infinity},
    };
    for (final edge in graph.edges) {
      matrix[edge.from]![edge.to] = matrix[edge.from]![edge.to]!
          .clamp(-infinity, edge.weight)
          .toInt();
      matrix[edge.to]![edge.from] = matrix[edge.to]![edge.from]!
          .clamp(-infinity, edge.weight)
          .toInt();
    }
    final steps = <GraphStep>[];
    for (final intermediate in labels) {
      for (final from in labels) {
        for (final to in labels) {
          if (matrix[from]![intermediate] == infinity ||
              matrix[intermediate]![to] == infinity) {
            continue;
          }
          final candidate =
              (matrix[from]![intermediate]! + matrix[intermediate]![to]!)
                  .toInt();
          if (candidate < matrix[from]![to]!) {
            matrix[from]![to] = candidate;
            steps.add(
              GraphStep(
                current: intermediate,
                frontier: [from, to],
                visited: {intermediate},
                distances: const {},
                distanceMatrix: {
                  for (final label in labels) label: Map.of(matrix[label]!),
                },
                status: '$from → $to improves through $intermediate.',
              ),
            );
          }
        }
      }
    }
    if (steps.isEmpty) {
      steps.add(
        GraphStep(
          current: '—',
          frontier: const [],
          visited: const {},
          distances: const {},
          distanceMatrix: {
            for (final label in labels) label: Map.of(matrix[label]!),
          },
          status: 'The direct edges already give all shortest paths.',
        ),
      );
    }
    return steps;
  }

  List<GraphStep> _prim(GraphData graph, String start) {
    final visited = <String>{start};
    final chosen = <String>{};
    final steps = <GraphStep>[
      GraphStep(
        current: start,
        frontier: const [],
        visited: Set.of(visited),
        distances: const {},
        totalWeight: 0,
      ),
    ];
    var totalWeight = 0;
    while (visited.length < graph.vertices.length) {
      GraphEdge? best;
      for (final edge in graph.edges) {
        final crossesBoundary =
            visited.contains(edge.from) != visited.contains(edge.to);
        if (crossesBoundary && (best == null || edge.weight < best.weight)) {
          best = edge;
        }
      }
      if (best == null) break;
      final next = visited.contains(best.from) ? best.to : best.from;
      visited.add(next);
      chosen.add(best.undirectedKey);
      totalWeight += best.weight;
      steps.add(
        _step(
          current: next,
          frontier: const [],
          visited: visited,
          distances: const {},
          activeEdge: best,
          highlightedEdges: chosen,
          totalWeight: totalWeight,
        ),
      );
    }
    return steps;
  }

  List<GraphStep> _kruskal(GraphData graph) {
    final parent = {for (final vertex in graph.vertices) vertex.id: vertex.id};
    String find(String value) {
      while (parent[value] != value) {
        parent[value] = parent[parent[value]]!;
        value = parent[value]!;
      }
      return value;
    }

    final selected = <String>{};
    var totalWeight = 0;
    final steps = <GraphStep>[];
    final sortedEdges = List.of(graph.edges)
      ..sort((a, b) => a.weight.compareTo(b.weight));
    for (final edge in sortedEdges) {
      final accepted = find(edge.from) != find(edge.to);
      if (accepted) {
        parent[find(edge.from)] = find(edge.to);
        selected.add(edge.undirectedKey);
        totalWeight += edge.weight;
      }
      steps.add(
        _step(
          current: accepted ? edge.to : edge.from,
          frontier: const [],
          visited: const {},
          distances: const {},
          activeEdge: edge,
          highlightedEdges: selected,
          totalWeight: totalWeight,
          status: accepted
              ? '${edge.from}—${edge.to} is accepted.'
              : '${edge.from}—${edge.to} is rejected: it creates a cycle.',
        ),
      );
    }
    return steps;
  }

  List<GraphStep> _topologicalSort(GraphData graph) {
    final adjacency = {
      for (final vertex in graph.vertices) vertex.id: <String>[],
    };
    final indegree = {for (final vertex in graph.vertices) vertex.id: 0};
    for (final edge in graph.edges) {
      adjacency[edge.from]!.add(edge.to);
      indegree[edge.to] = indegree[edge.to]! + 1;
    }
    final queue = <String>[
      for (final vertex in graph.vertices)
        if (indegree[vertex.id] == 0) vertex.id,
    ];
    final visited = <String>{};
    final steps = <GraphStep>[];
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      visited.add(current);
      for (final next in adjacency[current]!) {
        indegree[next] = indegree[next]! - 1;
        if (indegree[next] == 0) queue.add(next);
      }
      steps.add(
        GraphStep(
          current: current,
          frontier: List.of(queue),
          visited: Set.of(visited),
          distances: const {},
        ),
      );
    }
    if (visited.length != graph.vertices.length) {
      steps.add(
        GraphStep(
          current: '—',
          frontier: List.of(queue),
          visited: visited,
          distances: const {},
          status: 'Cycle detected: a topological order does not exist.',
        ),
      );
    }
    return steps;
  }

  Map<String, int> _initialDistances(GraphData graph, String start) => {
    for (final vertex in graph.vertices)
      vertex.id: vertex.id == start ? 0 : infinity,
  };

  Map<String, String?> _initialPrevious(GraphData graph) => {
    for (final vertex in graph.vertices) vertex.id: null,
  };

  GraphStep _step({
    required String current,
    required List<String> frontier,
    required Set<String> visited,
    required Map<String, int> distances,
    Map<String, String?> previous = const {},
    GraphEdge? activeEdge,
    Set<String> highlightedEdges = const {},
    String? status,
    int? pass,
    int? totalWeight,
  }) => GraphStep(
    current: current,
    frontier: frontier,
    visited: Set.of(visited),
    distances: Map.of(distances),
    previous: Map.of(previous),
    activeEdge: activeEdge,
    highlightedEdges: Set.of(highlightedEdges),
    status: status,
    pass: pass,
    totalWeight: totalWeight,
  );
}
