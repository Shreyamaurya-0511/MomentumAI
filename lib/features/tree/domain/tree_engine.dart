enum TreeTraversal { inorder, preorder, postorder, levelOrder }

extension TreeTraversalDetails on TreeTraversal {
  String get label => switch (this) {
    TreeTraversal.inorder => 'Inorder traversal',
    TreeTraversal.preorder => 'Preorder traversal',
    TreeTraversal.postorder => 'Postorder traversal',
    TreeTraversal.levelOrder => 'Level-order traversal',
  };

  String get rule => switch (this) {
    TreeTraversal.inorder => 'Left subtree → node → right subtree',
    TreeTraversal.preorder => 'Node → left subtree → right subtree',
    TreeTraversal.postorder => 'Left subtree → right subtree → node',
    TreeTraversal.levelOrder => 'Visit one depth level at a time using a queue',
  };
}

class BstNode {
  BstNode(this.value);
  final int value;
  BstNode? left;
  BstNode? right;
}

class TreeStep {
  const TreeStep({
    required this.current,
    required this.visited,
    required this.message,
  });
  final int current;
  final List<int> visited;
  final String message;
}

class TreeEngine {
  BstNode? build(List<int> values) {
    BstNode? root;
    for (final value in values) {
      root = insert(root, value);
    }
    return root;
  }

  BstNode insert(BstNode? root, int value) {
    if (root == null) return BstNode(value);
    if (value < root.value) {
      root.left = insert(root.left, value);
    } else if (value > root.value) {
      root.right = insert(root.right, value);
    }
    return root;
  }

  List<TreeStep> traverse(BstNode? root, TreeTraversal traversal) {
    if (root == null) return const [];
    final order = <int>[];
    switch (traversal) {
      case TreeTraversal.inorder:
        _inorder(root, order);
      case TreeTraversal.preorder:
        _preorder(root, order);
      case TreeTraversal.postorder:
        _postorder(root, order);
      case TreeTraversal.levelOrder:
        final queue = <BstNode>[root];
        while (queue.isNotEmpty) {
          final node = queue.removeAt(0);
          order.add(node.value);
          if (node.left != null) queue.add(node.left!);
          if (node.right != null) queue.add(node.right!);
        }
    }
    return [
      for (var index = 0; index < order.length; index++)
        TreeStep(
          current: order[index],
          visited: order.take(index + 1).toList(),
          message:
              'Visit ${order[index]} using ${traversal.label.toLowerCase()}.',
        ),
    ];
  }

  void _inorder(BstNode? node, List<int> order) {
    if (node == null) return;
    _inorder(node.left, order);
    order.add(node.value);
    _inorder(node.right, order);
  }

  void _preorder(BstNode? node, List<int> order) {
    if (node == null) return;
    order.add(node.value);
    _preorder(node.left, order);
    _preorder(node.right, order);
  }

  void _postorder(BstNode? node, List<int> order) {
    if (node == null) return;
    _postorder(node.left, order);
    _postorder(node.right, order);
    order.add(node.value);
  }
}
