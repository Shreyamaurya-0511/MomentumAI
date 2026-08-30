import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/graph_algorithm_engine.dart';
import '../../domain/graph_models.dart';

part 'graph_event.dart';
part 'graph_state.dart';

class GraphBloc extends Bloc<GraphEvent, GraphState> {
  GraphBloc({GraphAlgorithmEngine? engine})
    : _engine = engine ?? GraphAlgorithmEngine(),
      super(GraphState.initial()) {
    on<GraphAlgorithmChanged>((event, emit) {
      emit(state.copyWith(algorithm: event.algorithm, clearRun: true));
    });
    on<GraphStartChanged>((event, emit) {
      emit(state.copyWith(start: event.start, clearRun: true));
    });
    on<GraphDestinationChanged>((event, emit) {
      emit(state.copyWith(destination: event.destination, clearRun: true));
    });
    on<GraphVertexAdded>((event, emit) {
      if (state.isRunning || state.graph.vertices.length >= 12) return;
      final nextId = _nextVertexId(state.graph);
      emit(
        state.copyWith(
          graph: state.graph.copyWith(
            vertices: [
              ...state.graph.vertices,
              GraphVertex(id: nextId, position: event.position),
            ],
          ),
          clearRun: true,
        ),
      );
    });
    on<GraphVertexMoved>((event, emit) {
      if (state.isRunning) return;
      emit(
        state.copyWith(
          graph: state.graph.copyWith(
            vertices: state.graph.vertices
                .map(
                  (vertex) => vertex.id == event.id
                      ? vertex.copyWith(position: event.position)
                      : vertex,
                )
                .toList(),
          ),
        ),
      );
    });
    on<GraphVertexRemoved>((event, emit) {
      if (state.isRunning || state.graph.vertices.length <= 1) return;
      final vertices = state.graph.vertices
          .where((vertex) => vertex.id != event.id)
          .toList();
      final fallback = vertices.first.id;
      emit(
        state.copyWith(
          graph: state.graph.copyWith(
            vertices: vertices,
            edges: state.graph.edges
                .where((edge) => edge.from != event.id && edge.to != event.id)
                .toList(),
          ),
          start: state.start == event.id ? fallback : null,
          destination: state.destination == event.id ? fallback : null,
          clearRun: true,
        ),
      );
    });
    on<GraphEdgeAdded>((event, emit) {
      if (state.isRunning || event.from == event.to) return;
      final exists = state.graph.edges.any(
        (edge) =>
            (edge.from == event.from && edge.to == event.to) ||
            (edge.from == event.to && edge.to == event.from),
      );
      if (exists) return;
      emit(
        state.copyWith(
          graph: state.graph.copyWith(
            edges: [
              ...state.graph.edges,
              GraphEdge(from: event.from, to: event.to, weight: event.weight),
            ],
          ),
          clearRun: true,
        ),
      );
    });
    on<GraphEdgeRemoved>((event, emit) {
      if (state.isRunning) return;
      emit(
        state.copyWith(
          graph: state.graph.copyWith(
            edges: state.graph.edges
                .where((edge) => edge != event.edge)
                .toList(),
          ),
          clearRun: true,
        ),
      );
    });
    on<GraphRunRequested>((event, emit) {
      if (state.isRunning) return;
      if (state.algorithm == GraphAlgorithm.dijkstra &&
          state.graph.edges.any((edge) => edge.weight < 0)) {
        emit(
          state.copyWith(
            message: 'Dijkstra requires non-negative edge weights.',
          ),
        );
        return;
      }
      final steps = _engine.run(
        graph: state.graph,
        algorithm: state.algorithm,
        start: state.start,
      );
      if (steps.isEmpty) {
        emit(
          state.copyWith(
            message: 'No reachable nodes were found from ${state.start}.',
            clearRun: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          steps: steps,
          stepIndex: 0,
          isRunning: true,
          message: null,
        ),
      );
    });
    on<GraphStepAdvanced>((event, emit) {
      if (!state.isRunning) return;
      if (state.stepIndex + 1 >= state.steps.length) {
        emit(state.copyWith(isRunning: false));
      } else {
        emit(state.copyWith(stepIndex: state.stepIndex + 1));
      }
    });
    on<GraphResetRequested>(
      (event, emit) => emit(state.copyWith(clearRun: true, message: null)),
    );
  }

  final GraphAlgorithmEngine _engine;

  String _nextVertexId(GraphData graph) {
    for (var code = 65; code <= 90; code++) {
      final id = String.fromCharCode(code);
      if (graph.vertices.every((vertex) => vertex.id != id)) return id;
    }
    return 'V${graph.vertices.length + 1}';
  }
}
