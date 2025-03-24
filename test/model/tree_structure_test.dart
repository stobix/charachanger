import 'package:flutter_test/flutter_test.dart';
import 'package:charachanger/model/tree_structure.dart';

void main() {
  group('TreeStructure Tests', () {
    late TreeStructure<String, String, String> tree;

    setUp(() {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
        nodes: [
          TreeNode<String, String, String>(
            address: 'child1',
            nodeData: 'Child 1',
            nodes: [
              TreeNode<String, String, String>(
                address: 'child1.1',
                nodeData: 'Child 1.1',
              ),
              TreeNode<String, String, String>(
                address: 'child1.2',
                nodeData: 'Child 1.2',
                nodes: [
                  TreeNode<String, String, String>(
                    address: 'child1.2.1',
                    nodeData: 'Child 1.2.1',
                  ),
                ],
              ),
            ],
          ),
          TreeNode<String, String, String>(
            address: 'child2',
            nodeData: 'Child 2',
            nodes: [
              TreeNode<String, String, String>(
                address: 'child2.1',
                nodeData: 'Child 2.1',
              ),
              TreeNode<String, String, String>(
                address: 'child2.2',
                nodeData: 'Child 2.2',
              ),
            ],
          ),
        ],
      );
      tree = TreeStructure(root: root);
    });

    test('Find node by address', () {
      var node = tree.root.findNode('child1.1');
      expect(node, isNotNull);
    });

    test('Move node to a new parent', () {
      var result = tree.move('child1.1', 'child2');
      expect(result, isTrue);

      var newParent = tree.root.findNode('child2');
      expect(newParent?.nodes.any((node) => node.address == 'child1.1'), isTrue);

      var oldParent = tree.root.findNode('child1');
      expect(oldParent?.nodes.any((node) => node.address == 'child1.1'), isFalse);
    });

    test('Fail to move non-existent node', () {
      var result = tree.move('nonexistent', 'child2');
      expect(result, isFalse);
    });

    test('Fail to move to non-existent target', () {
      var result = tree.move('child1.1', 'nonexistent');
      expect(result, isFalse);
    });

    test('Add and retrieve nodes and leaves', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
      );
      var child1 = TreeNode<String, String, String>(
        address: 'child1',
        nodeData: 'Child 1',
      );
      var child2 = TreeNode<String, String, String>(
        address: 'child2',
        nodeData: 'Child 2',
      );
      var leaf1 = TreeLeaf<String, String>(
        address: 'leaf1',
        leafData: 'Leaf 1',
      );
      var leaf2 = TreeLeaf<String, String>(
        address: 'leaf2',
        leafData: 'Leaf 2',
      );

      root.addNode(child1);
      root.addNode(child2);
      child1.addLeaf(leaf1);
      child2.addLeaf(leaf2);

      expect(root.nodes.length, 2);
      expect(child1.leaves.length, 1);
      expect(child2.leaves.length, 1);
      expect(child1.leaves.first.leafData, 'Leaf 1');
      expect(child2.leaves.first.leafData, 'Leaf 2');
    });

    test('TreeStructure with different node and leaf types', () {
      var root = TreeNode<int, String, double>(
        address: 1,
        nodeData: 'Root Node',
        nodes: [
          TreeNode<int, String, double>(
            address: 2,
            nodeData: 'Child Node 1',
            nodes: [],
            leaves: [
              TreeLeaf<int, double>(address: 101, leafData: 10.5),
              TreeLeaf<int, double>(address: 102, leafData: 20.5),
            ],
          ),
          TreeNode<int, String, double>(
            address: 3,
            nodeData: 'Child Node 2',
            nodes: [],
            leaves: [
              TreeLeaf<int, double>(address: 201, leafData: 30.5),
            ],
          ),
        ],
      );

      var tree = TreeStructure<int, String, double>(root: root);

      // Verify root node
      expect(tree.root.address, 1);
      expect(tree.root.nodeData, 'Root Node');

      // Verify child nodes
      expect(tree.root.nodes.length, 2);
      expect(tree.root.nodes[0].address, 2);
      expect(tree.root.nodes[0].nodeData, 'Child Node 1');
      expect(tree.root.nodes[1].address, 3);
      expect(tree.root.nodes[1].nodeData, 'Child Node 2');

      // Verify leaves
      expect(tree.root.nodes[0].leaves.length, 2);
      expect(tree.root.nodes[0].leaves[0].leafData, 10.5);
      expect(tree.root.nodes[0].leaves[1].leafData, 20.5);
      expect(tree.root.nodes[1].leaves.length, 1);
      expect(tree.root.nodes[1].leaves[0].leafData, 30.5);
    });

    test('Move node with different types', () {
      var root = TreeNode<int, String, double>(
        address: 1,
        nodeData: 'Root Node',
        nodes: [
          TreeNode<int, String, double>(
            address: 2,
            nodeData: 'Child Node 1',
            nodes: [],
          ),
          TreeNode<int, String, double>(
            address: 3,
            nodeData: 'Child Node 2',
            nodes: [],
          ),
        ],
      );

      var tree = TreeStructure<int, String, double>(root: root);

      // Add a new node to Child Node 1
      var newNode = TreeNode<int, String, double>(
        address: 4,
        nodeData: 'New Node',
        nodes: [],
      );
      tree.root.nodes[0].addNode(newNode);

      // Move the new node to Child Node 2
      var result = tree.move(4, 3);
      expect(result, isTrue);

      // Verify the move
      var newParent = tree.root.findNode(3);
      expect(newParent?.nodes.any((node) => node.address == 4), isTrue);

      var oldParent = tree.root.findNode(2);
      expect(oldParent?.nodes.any((node) => node.address == 4), isFalse);
    });

    test('Move leaf to a new parent', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
      );
      var child1 = TreeNode<String, String, String>(
        address: 'child1',
        nodeData: 'Child 1',
      );
      var child2 = TreeNode<String, String, String>(
        address: 'child2',
        nodeData: 'Child 2',
      );
      var leaf = TreeLeaf<String, String>(
        address: 'leaf1',
        leafData: 'Leaf 1',
      );

      root.addNode(child1);
      root.addNode(child2);
      child1.addLeaf(leaf);

      var tree = TreeStructure<String, String, String>(root: root);

      // Move the leaf from child1 to child2
      var result = tree.root.moveLeaf('leaf1', 'child2');
      expect(result, isTrue);

      // Verify the move
      expect(child1.leaves.any((l) => l.address == 'leaf1'), isFalse);
      expect(child2.leaves.any((l) => l.address == 'leaf1'), isTrue);
    });

    test('Get all nodes except root', () {
      var testTree = TreeStructure<String, String, String>(
        root: TreeNode<String, String, String>(
          address: 'root',
          nodeData: 'Root Node',
          nodes: [
            TreeNode<String, String, String>(
              address: 'child1',
              nodeData: 'Child 1',
              nodes: [
                TreeNode<String, String, String>(
                  address: 'child1.1',
                  nodeData: 'Child 1.1',
                ),
                TreeNode<String, String, String>(
                  address: 'child1.2',
                  nodeData: 'Child 1.2',
                ),
              ],
            ),
            TreeNode<String, String, String>(
              address: 'child2',
              nodeData: 'Child 2',
              nodes: [
                TreeNode<String, String, String>(
                  address: 'child2.1',
                  nodeData: 'Child 2.1',
                ),
              ],
            ),
          ],
        ),
      );

      var allNodes = testTree.allNodes;
      expect(allNodes.length, 5); // Includes all nodes except the root
      expect(
        allNodes.map((node) => node.nodeData),
        containsAll(['Child 1', 'Child 1.1', 'Child 1.2', 'Child 2', 'Child 2.1']),
      );
    });

    test('Add node to specific address', () {
      var testTree = TreeStructure<String, String, String>(
        root: TreeNode<String, String, String>(
          address: 'root',
          nodeData: 'Root Node',
          nodes: [
            TreeNode<String, String, String>(
              address: 'child1',
              nodeData: 'Child 1',
            ),
          ],
        ),
      );

      var newNode = TreeNode<String, String, String>(
        address: 'child2',
        nodeData: 'Child 2',
      );

      testTree.addNodeToAddress('child1', newNode);

      var parent = testTree.root.findNode('child1');
      expect(parent?.nodes.any((node) => node.address == 'child2'), isTrue);
    });

    test('Add leaf to specific address', () {
      var testTree = TreeStructure<String, String, String>(
        root: TreeNode<String, String, String>(
          address: 'root',
          nodeData: 'Root Node',
          nodes: [
            TreeNode<String, String, String>(
              address: 'child1',
              nodeData: 'Child 1',
            ),
          ],
        ),
      );

      var newLeaf = TreeLeaf<String, String>(
        address: 'leaf1',
        leafData: 'Leaf 1',
      );

      testTree.addLeafToAddress('child1', newLeaf);

      var parent = testTree.root.findNode('child1');
      expect(parent?.leaves.any((leaf) => leaf.address == 'leaf1'), isTrue);
    });

    test('Fail to add node to non-existent address', () {
      var newNode = TreeNode<String, String, String>(
        address: 'child3',
        nodeData: 'Child 3',
      );

      expect(
        () => tree.addNodeToAddress('nonexistent', newNode),
        throwsException,
      );
    });

    test('Fail to add leaf to non-existent address', () {
      var newLeaf = TreeLeaf<String, String>(
        address: 'leaf1',
        leafData: 'Leaf 1',
      );

      expect(
        () => tree.addLeafToAddress('nonexistent', newLeaf),
        throwsException,
      );
    });

    test('getNode should return the correct node', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
        nodes: [
          TreeNode<String, String, String>(
            address: 'child1',
            nodeData: 'Child Node 1',
          ),
          TreeNode<String, String, String>(
            address: 'child2',
            nodeData: 'Child Node 2',
          ),
        ],
      );
      var tree = TreeStructure<String, String, String>(root: root);

      var node = tree.getNode('child1');
      expect(node, isNotNull);
      expect(node!.address, 'child1');
      expect(node.nodeData, 'Child Node 1');
    });

    test('getNode should return null for non-existent node', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
      );
      var tree = TreeStructure<String, String, String>(root: root);

      var node = tree.getNode('nonexistent');
      expect(node, isNull);
    });

    test('getLeaf should return the correct leaf', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
        leaves: [
          TreeLeaf<String, String>(
            address: 'leaf1',
            leafData: 'Leaf Data 1',
          ),
        ],
      );
      var tree = TreeStructure<String, String, String>(root: root);

      var leaf = tree.getLeaf('leaf1');
      expect(leaf, isNotNull);
      expect(leaf!.address, 'leaf1');
      expect(leaf.leafData, 'Leaf Data 1');
    });

    test('getLeaf should return null for non-existent leaf', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
      );
      var tree = TreeStructure<String, String, String>(root: root);

      var leaf = tree.getLeaf('nonexistent');
      expect(leaf, isNull);
    });

    test('Move works for both leaves and nodes', () {
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
        nodes: [
          TreeNode<String, String, String>(
            address: 'child1',
            nodeData: 'Child 1',
            nodes: [
              TreeNode<String, String, String>(
                address: 'child1.1',
                nodeData: 'Child 1.1',
              ),
            ],
            leaves: [
              TreeLeaf<String, String>(
                address: 'leaf1',
                leafData: 'Leaf 1',
              ),
            ],
          ),
          TreeNode<String, String, String>(
            address: 'child2',
            nodeData: 'Child 2',
          ),
        ],
      );

      var tree = TreeStructure<String, String, String>(root: root);

      // Move a node
      var moveNodeResult = tree.move('child1.1', 'child2');
      expect(moveNodeResult, isTrue);
      expect(
        tree.root.findNode('child2')?.nodes.any((node) => node.address == 'child1.1'),
        isTrue,
      );
      expect(
        tree.root.findNode('child1')?.nodes.any((node) => node.address == 'child1.1'),
        isFalse,
      );

      // Move a leaf
      var moveLeafResult = tree.move('leaf1', 'child2');
      expect(moveLeafResult, isTrue);
      expect(
        tree.root.findNode('child2')?.leaves.any((leaf) => leaf.address == 'leaf1'),
        isTrue,
      );
      expect(
        tree.root.findNode('child1')?.leaves.any((leaf) => leaf.address == 'leaf1'),
        isFalse,
      );
    });
  });
  group('TreeNode move checks', () {
    test('should prevent moving a node to one of its child addresses', () {
      final root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'rootData',
      );

      final child1 = TreeNode<String, String, String>(
        address: 'child1',
        nodeData: 'child1Data',
      );

      final child2 = TreeNode<String, String, String>(
        address: 'child2',
        nodeData: 'child2Data',
      );

      root.addNode(child1);
      child1.addNode(child2);

      final result = root.moveNode('child1', 'child2');
      expect(result, isFalse, reason: 'Should not allow moving a node to one of its child addresses');
    });

    test('should allow moving a node to a valid target', () {
      final root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'rootData',
      );

      final child1 = TreeNode<String, String, String>(
        address: 'child1',
        nodeData: 'child1Data',
      );

      final child2 = TreeNode<String, String, String>(
        address: 'child2',
        nodeData: 'child2Data',
      );

      root.addNode(child1);
      root.addNode(child2);

      final result = root.moveNode('child1', 'child2');
      expect(result, isTrue, reason: 'Should allow moving a node to a valid target');
      expect(child2.nodes.length, 1, reason: 'child1 should now be a child of child2');
      expect(child2.nodes.first.address, 'child1');
    });
  });
  group('TreeStructure', () {
    test('getParentNode should return the correct parent node', () {
      // Create a tree structure
      var root = TreeNode<String, String, String>(
        address: 'root',
        nodeData: 'Root Node',
      );

      var child1 = TreeNode<String, String, String>(
        address: 'child1',
        nodeData: 'Child 1',
      );

      var child2 = TreeNode<String, String, String>(
        address: 'child2',
        nodeData: 'Child 2',
      );

      var grandchild = TreeNode<String, String, String>(
        address: 'grandchild',
        nodeData: 'Grandchild',
      );

      root.addNode(child1);
      root.addNode(child2);
      child1.addNode(grandchild);

      var tree = TreeStructure<String, String, String>(root: root);

      // Test getParentNode
      expect(tree.getParentNode('child1')?.address, 'root');
      expect(tree.getParentNode('child2')?.address, 'root');
      expect(tree.getParentNode('grandchild')?.address, 'child1');
      expect(tree.getParentNode('root'), isNull);
    });
  });
}
