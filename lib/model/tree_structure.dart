class TreeLeaf<AddressType, LeafData> {
  final AddressType address;
  final LeafData leafData;

  TreeLeaf({
    required this.address,
    required this.leafData,
  });
}

class TreeNode<AddressType, NodeData, LeafData> {
  final AddressType address;
  final NodeData nodeData; // Made non-nullable
  final List<TreeNode<AddressType, NodeData, LeafData>> nodes;
  final List<TreeLeaf<AddressType, LeafData>> leaves;

  TreeNode({
    required this.address,
    required this.nodeData, // Marked as required
    List<TreeNode<AddressType, NodeData, LeafData>>? nodes,
    List<TreeLeaf<AddressType, LeafData>>? leaves,
  })  : nodes = nodes ?? [],
        leaves = leaves ?? [];

  TreeNode<AddressType, NodeData, LeafData>? findNode(AddressType targetAddress) {
    if (address == targetAddress) return this;
    for (var node in nodes) {
      var result = node.findNode(targetAddress);
      if (result != null) return result;
    }
    return null;
  }

  bool moveNode(AddressType sourceAddress, AddressType targetAddress) {
    var sourceParent = _findParentOf(sourceAddress);
    var targetNode = findNode(targetAddress);

    if (sourceParent == null || targetNode == null) return false;

    // Prevent moving a node to one of its child addresses
    var sourceNode = sourceParent.nodes.firstWhere(
      (node) => node.address == sourceAddress,
      orElse: () => throw Exception("Source node not found"),
    );
    if (sourceNode.findNode(targetAddress) != null) {
      return false; // Return false instead of throwing an exception
    }

    sourceParent.nodes.remove(sourceNode);
    targetNode.nodes.add(sourceNode);
    return true;
  }

  bool moveLeaf(AddressType sourceAddress, AddressType targetAddress) {
    var sourceParent = _findParentOfLeaf(sourceAddress);
    var targetNode = findNode(targetAddress);

    if (sourceParent == null || targetNode == null) return false;

    var sourceLeaf = sourceParent.leaves.firstWhere(
      (leaf) => leaf.address == sourceAddress,
      orElse: () => throw Exception("Source leaf not found"),
    );

    sourceParent.leaves.remove(sourceLeaf);
    targetNode.leaves.add(sourceLeaf);
    return true;
  }

  void addNode(TreeNode<AddressType, NodeData, LeafData> node) {
    nodes.add(node);
  }

  void addLeaf(TreeLeaf<AddressType, LeafData> leaf) {
    leaves.add(leaf);
  }

  void addAllNodes(List<TreeNode<AddressType, NodeData, LeafData>> nodesToAdd) {
    nodes.addAll(nodesToAdd);
  }

  void addAllLeaves(List<TreeLeaf<AddressType, LeafData>> leavesToAdd) {
    leaves.addAll(leavesToAdd);
  }

  TreeNode<AddressType, NodeData, LeafData>? _findParentOf(AddressType childAddress) {
    for (var node in nodes) {
      if (node.address == childAddress) return this;
      var result = node._findParentOf(childAddress);
      if (result != null) return result;
    }
    return null;
  }

  TreeNode<AddressType, NodeData, LeafData>? _findParentOfLeaf(AddressType leafAddress) {
    for (var leaf in leaves) {
      if (leaf.address == leafAddress) return this;
    }
    for (var node in nodes) {
      var result = node._findParentOfLeaf(leafAddress);
      if (result != null) return result;
    }
    return null;
  }

  TreeNode<AddressType, NodeData, LeafData>? getParentNode(AddressType childAddress) {
    return _findParentOf(childAddress);
  }

  List<TreeNode<AddressType, NodeData, LeafData>> get allNodes {
    List<TreeNode<AddressType, NodeData, LeafData>> allNodes = [];
    for (var node in nodes) {
      allNodes.add(node);
      allNodes.addAll(node.allNodes);
    }
    return allNodes;
  }

  List<TreeLeaf<AddressType, LeafData>> get allLeaves {
    List<TreeLeaf<AddressType, LeafData>> allLeaves = [];
    allLeaves.addAll(leaves);
    for (var node in nodes) {
      allLeaves.addAll(node.allLeaves);
    }
    return allLeaves;
  }
}

class TreeStructure<AddressType, NodeData, LeafData> {
  final TreeNode<AddressType, NodeData, LeafData> root;

  TreeStructure({required this.root});

  bool move(AddressType sourceAddress, AddressType targetAddress) {
    return root.moveLeaf(sourceAddress, targetAddress) || root.moveNode(sourceAddress, targetAddress);
  }

  List<TreeNode<AddressType, NodeData, LeafData>> get allNodes {
    return [...root.nodes.expand((node) => [node, ...node.allNodes])];
  }

  void addNodeToAddress(AddressType targetAddress, TreeNode<AddressType, NodeData, LeafData> node) {
    var targetNode = root.findNode(targetAddress);
    if (targetNode == null) {
      throw Exception("Target node with address $targetAddress not found");
    }
    targetNode.addNode(node);
  }

  void addLeafToAddress(AddressType targetAddress, TreeLeaf<AddressType, LeafData> leaf) {
    var targetNode = root.findNode(targetAddress);
    if (targetNode == null) {
      throw Exception("Target node with address $targetAddress not found");
    }
    targetNode.addLeaf(leaf);
  }

  TreeNode<AddressType, NodeData, LeafData>? getNode(AddressType? address) {
    return address == null ? root : root.findNode(address);
  }

  TreeLeaf<AddressType, LeafData>? getLeaf(AddressType address) {
    for (var leaf in root.allLeaves) {
      if (leaf.address == address) {
        return leaf;
      }
    }
    return null;
  }

  TreeNode<AddressType, NodeData, LeafData>? getParentNode(AddressType address) {
    return root.getParentNode(address);
  }
}
