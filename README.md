# AlgoVision

**AlgoVision** is an interactive Flutter platform for learning data structures
and algorithms by watching each decision happen. Build an input, run an
algorithm, control its speed, inspect its state, and review the final result.

## Highlights

- Animated graph, sorting, tree, and dynamic-programming visualizers
- Editable graph canvas: add, drag, connect, and delete nodes and edges
- Step-by-step execution with adjustable animation speed
- Final traversal, shortest-path, minimum-spanning-tree, and DP results
- Tabular matrix and dynamic-programming-table displays
- Global dark-mode control and animated splash screen
- App-wide Firebase AI tutor for algorithm questions

## Interactive labs

| Lab | Supported topics |
| --- | --- |
| Graph Lab | BFS, DFS, Dijkstra, Bellman-Ford, Floyd-Warshall, Prim, Kruskal, and topological sort |
| Sorting Lab | Bubble sort, merge sort, quick sort, and heap sort with animated comparisons, swaps, splits, and merges |
| Trees Lab | Binary-search-tree insertion plus inorder, preorder, postorder, and level-order traversal |
| Dynamic Programming Lab | Fibonacci, 0/1 knapsack, and longest common subsequence (LCS) |

## Graph Lab capabilities

- Tap the canvas in edit mode to add a node.
- Drag nodes to arrange the graph.
- Connect two nodes and choose an edge weight.
- Remove selected nodes or edges.
- Choose a start node and destination where the algorithm supports it.
- Review queue/stack state, visited nodes, distances, paths, MST edges, and
  Floyd-Warshall matrices during the animation.

## AI tutor

The floating sparkle button opens a chat available throughout the app. It uses
Firebase AI and Firebase App Check to ask Gemini for DSA explanations and
learning help.

For a public release, configure Firebase AI quotas, enable App Check, and use
the correct production App Check providers. Do **not** add a private Gemini API
key or Firebase service-account key to the repository.


