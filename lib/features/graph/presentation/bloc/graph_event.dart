part of 'graph_bloc.dart';

sealed class GraphEvent extends Equatable {
  const GraphEvent();

  @override
  List<Object?> get props => [];
}

class GraphAlgorithmChanged extends GraphEvent {
  const GraphAlgorithmChanged(this.algorithm);
  final GraphAlgorithm algorithm;
  @override
  List<Object> get props => [algorithm];
}

class GraphStartChanged extends GraphEvent {
  const GraphStartChanged(this.start);
  final String start;
  @override
  List<Object> get props => [start];
}

class GraphDestinationChanged extends GraphEvent {
  const GraphDestinationChanged(this.destination);
  final String destination;
  @override
  List<Object> get props => [destination];
}

class GraphVertexAdded extends GraphEvent {
  const GraphVertexAdded(this.position);
  final Offset position;
  @override
  List<Object> get props => [position];
}

class GraphVertexMoved extends GraphEvent {
  const GraphVertexMoved(this.id, this.position);
  final String id;
  final Offset position;
  @override
  List<Object> get props => [id, position];
}

class GraphVertexRemoved extends GraphEvent {
  const GraphVertexRemoved(this.id);
  final String id;
  @override
  List<Object> get props => [id];
}

class GraphEdgeAdded extends GraphEvent {
  const GraphEdgeAdded({
    required this.from,
    required this.to,
    required this.weight,
  });
  final String from;
  final String to;
  final int weight;
  @override
  List<Object> get props => [from, to, weight];
}

class GraphEdgeRemoved extends GraphEvent {
  const GraphEdgeRemoved(this.edge);
  final GraphEdge edge;
  @override
  List<Object> get props => [edge];
}

class GraphRunRequested extends GraphEvent {
  const GraphRunRequested();
}

class GraphStepAdvanced extends GraphEvent {
  const GraphStepAdvanced();
}

class GraphResetRequested extends GraphEvent {
  const GraphResetRequested();
}
