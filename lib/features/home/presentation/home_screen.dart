import 'package:flutter/material.dart';

import '../../dp/presentation/dp_screen.dart';
import '../../graph/presentation/graph_screen.dart';
import '../../sorting/presentation/sorting_screen.dart';
import '../../tree/presentation/tree_screen.dart';
import '../widgets/algorithm_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AlgoVision')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Learn Algorithms',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 60,
                ),
              ),
              const SizedBox(height: 20),
              _CardRow(
                first: AlgorithmCard(
                  title: 'Graph Algorithms',
                  subtitle: 'Paths, traversals, MST and DAGs.',
                  icon: Icons.account_tree_outlined,
                  backgroundColor: Color(0xFFF472B6),

                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GraphScreen()),
                  ),
                ),
                second: AlgorithmCard(
                  title: 'Sorting',
                  subtitle: 'Bubble, Merge, Quick and Heap.',
                  icon: Icons.sort,
                  backgroundColor: Color(0xFF22D3EE),

                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SortingScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _CardRow(
                first: AlgorithmCard(
                  title: 'Trees',
                  subtitle: 'BSTs and tree traversals.',
                  icon: Icons.account_tree,
                  backgroundColor: Color(0xFFFB923C),

                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TreeScreen()),
                  ),
                ),
                second: AlgorithmCard(
                  title: 'Dynamic Programming',
                  subtitle: 'Build dynamic-programming tables.',
                  icon: Icons.grid_view_rounded,
                  backgroundColor: Colors.green.shade500,

                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DynamicProgrammingScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: AspectRatio(aspectRatio: 1, child: first)),
      const SizedBox(width: 12),
      Expanded(child: AspectRatio(aspectRatio: 1, child: second)),
    ],
  );
}
