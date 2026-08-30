part of 'graph_bloc.dart';

class GraphState extends Equatable {
  const GraphState({
    required this.graph,
    required this.algorithm,
    required this.start,
    required this.destination,
    this.steps = const [],
    this.stepIndex = -1,
    this.isRunning = false,
    this.message,
  });

  factory GraphState.initial() => GraphState(
    graph: GraphData.example(),
    algorithm: GraphAlgorithm.bfs,
    start: 'A',
    destination: 'E',
  );

  final GraphData graph;
  final GraphAlgorithm algorithm;
  final String start;
  final String destination;
  final List<GraphStep> steps;
  final int stepIndex;
  final bool isRunning;
  final String? message;

  GraphStep? get currentStep =>
      stepIndex >= 0 && stepIndex < steps.length ? steps[stepIndex] : null;

  GraphState copyWith({
    GraphData? graph,
    GraphAlgorithm? algorithm,
    String? start,
    String? destination,
    List<GraphStep>? steps,
    int? stepIndex,
    bool? isRunning,
    String? message,
    bool clearRun = false,
  }) {
    return GraphState(
      graph: graph ?? this.graph,
      algorithm: algorithm ?? this.algorithm,
      start: start ?? this.start,
      destination: destination ?? this.destination,
      steps: clearRun ? const [] : steps ?? this.steps,
      stepIndex: clearRun ? -1 : stepIndex ?? this.stepIndex,
      isRunning: clearRun ? false : isRunning ?? this.isRunning,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    graph,
    algorithm,
    start,
    destination,
    steps,
    stepIndex,
    isRunning,
    message,
  ];
}
