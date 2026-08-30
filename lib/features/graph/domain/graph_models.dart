import 'dart:ui';

import 'package:equatable/equatable.dart';

enum GraphAlgorithm {
  bfs,
  dfs,
  dijkstra,
  bellmanFord,
  floydWarshall,
  prim,
  kruskal,
  topologicalSort,
}

extension GraphAlgorithmDetails on GraphAlgorithm {
  String get label => switch (this) {
    GraphAlgorithm.bfs => 'Breadth-first search',
    GraphAlgorithm.dfs => 'Depth-first search',
    GraphAlgorithm.dijkstra => 'Dijkstra shortest path',
    GraphAlgorithm.bellmanFord => 'Bellman-Ford shortest path',
    GraphAlgorithm.floydWarshall => 'Floyd-Warshall all-pairs paths',
    GraphAlgorithm.prim => "Prim's minimum spanning tree",
    GraphAlgorithm.kruskal => "Kruskal's minimum spanning tree",
    GraphAlgorithm.topologicalSort => 'Topological sort',
  };

  String get shortLabel => switch (this) {
    GraphAlgorithm.bfs => 'BFS',
    GraphAlgorithm.dfs => 'DFS',
    GraphAlgorithm.dijkstra => 'Dijkstra',
    GraphAlgorithm.bellmanFord => 'Bellman-Ford',
    GraphAlgorithm.floydWarshall => 'Floyd-Warshall',
    GraphAlgorithm.prim => 'Prim',
    GraphAlgorithm.kruskal => 'Kruskal',
    GraphAlgorithm.topologicalSort => 'Topological sort',
  };

  String get description => switch (this) {
    GraphAlgorithm.bfs => 'Explores neighbours level by level using a queue.',
    GraphAlgorithm.dfs => 'Explores one branch deeply before backtracking.',
    GraphAlgorithm.dijkstra =>
      'Finds shortest paths with non-negative weights.',
    GraphAlgorithm.bellmanFord =>
      'Relaxes every directed edge and detects negative cycles.',
    GraphAlgorithm.floydWarshall =>
      'Improves every pairwise path through each intermediate node.',
    GraphAlgorithm.prim =>
      'Grows one minimum spanning tree using the lightest crossing edge.',
    GraphAlgorithm.kruskal =>
      'Builds a minimum spanning tree while rejecting cycle-forming edges.',
    GraphAlgorithm.topologicalSort =>
      'Orders a directed acyclic graph so every edge points forward.',
  };

  String get complexity => switch (this) {
    GraphAlgorithm.bfs ||
    GraphAlgorithm.dfs ||
    GraphAlgorithm.topologicalSort => 'Time O(V + E)  •  Space O(V)',
    GraphAlgorithm.dijkstra ||
    GraphAlgorithm.prim => 'Time O(V²)  •  Space O(V)',
    GraphAlgorithm.bellmanFord => 'Time O(VE)  •  Space O(V)',
    GraphAlgorithm.floydWarshall => 'Time O(V³)  •  Space O(V²)',
    GraphAlgorithm.kruskal => 'Time O(E log E)  •  Space O(V)',
  };

  bool get usesDirectedEdges =>
      this == GraphAlgorithm.bellmanFord ||
      this == GraphAlgorithm.topologicalSort;
  bool get supportsDestination =>
      this == GraphAlgorithm.dijkstra || this == GraphAlgorithm.bellmanFord;
}

class GraphVertex extends Equatable {
  const GraphVertex({required this.id, required this.position});

  final String id;
  final Offset position;

  GraphVertex copyWith({Offset? position}) =>
      GraphVertex(id: id, position: position ?? this.position);

  @override
  List<Object> get props => [id, position];
}

class GraphEdge extends Equatable {
  const GraphEdge({required this.from, required this.to, required this.weight});

  final String from;
  final String to;
  final int weight;

  String get key => '$from-$to';
  String get undirectedKey =>
      from.compareTo(to) <= 0 ? '$from-$to' : '$to-$from';

  @override
  List<Object> get props => [from, to, weight];
}

class GraphStep extends Equatable {
  const GraphStep({
    required this.current,
    required this.frontier,
    required this.visited,
    required this.distances,
    this.activeEdge,
    this.previous = const {},
    this.highlightedEdges = const {},
    this.distanceMatrix = const {},
    this.status,
    this.pass,
    this.totalWeight,
  });

  final String current;
  final List<String> frontier;
  final Set<String> visited;
  final Map<String, int> distances;
  final GraphEdge? activeEdge;
  final Map<String, String?> previous;
  final Set<String> highlightedEdges;
  final Map<String, Map<String, int>> distanceMatrix;
  final String? status;
  final int? pass;
  final int? totalWeight;

  @override
  List<Object?> get props => [
    current,
    frontier,
    visited,
    distances,
    activeEdge,
    previous,
    highlightedEdges,
    distanceMatrix,
    status,
    pass,
    totalWeight,
  ];
}

class GraphData extends Equatable {
  const GraphData({required this.vertices, required this.edges});

  final List<GraphVertex> vertices;
  final List<GraphEdge> edges;

  factory GraphData.example() => const GraphData(
    vertices: [
      GraphVertex(id: 'A', position: Offset(170, 55)),
      GraphVertex(id: 'B', position: Offset(65, 155)),
      GraphVertex(id: 'C', position: Offset(275, 155)),
      GraphVertex(id: 'D', position: Offset(65, 275)),
      GraphVertex(id: 'E', position: Offset(275, 275)),
    ],
    edges: [
      GraphEdge(from: 'A', to: 'B', weight: 4),
      GraphEdge(from: 'A', to: 'C', weight: 2),
      GraphEdge(from: 'B', to: 'C', weight: 1),
      GraphEdge(from: 'B', to: 'D', weight: 5),
      GraphEdge(from: 'C', to: 'E', weight: 8),
      GraphEdge(from: 'D', to: 'E', weight: 2),
    ],
  );

  GraphData copyWith({List<GraphVertex>? vertices, List<GraphEdge>? edges}) =>
      GraphData(
        vertices: vertices ?? this.vertices,
        edges: edges ?? this.edges,
      );

  @override
  List<Object> get props => [vertices, edges];
}
