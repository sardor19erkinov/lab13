import 'package:flutter/material.dart';
import 'shopping_list_demo.dart';

class ShoppingGridDemo extends StatefulWidget {
  const ShoppingGridDemo({super.key});

  @override
  State<ShoppingGridDemo> createState() => _ShoppingGridDemoState();
}

class _ShoppingGridDemoState extends State<ShoppingGridDemo> {
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _textController = TextEditingController();
  final _items = <ShoppingItem>[
    const ShoppingItem('Milk', '2 litres'),
    const ShoppingItem('Bread', 'whole wheat'),
    const ShoppingItem('Rice', '1 kg'),
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _addItem() {
    final name = _textController.text.trim();
    if (name.isEmpty) return;
    _items.insert(0, ShoppingItem(name, '1 unit'));
    _gridKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );
    _textController.clear();
    setState(() {});
  }

  void _removeAt(int index) {
    final removed = _items.removeAt(index);
    _gridKey.currentState!.removeItem(
      index,
      (context, animation) => _buildRemovedCard(removed, animation),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {});
  }

  Future<void> _clearAll() async {
    while (_items.isNotEmpty && mounted) {
      _removeAt(0);
      await Future.delayed(const Duration(milliseconds: 80));
    }
  }

  Widget _buildCard(ShoppingItem item, {bool removing = false}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    item.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (removing)
              const Icon(Icons.close)
            else
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  final index = _items.indexOf(item);
                  if (index != -1) _removeAt(index);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddedCard(ShoppingItem item, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: _buildCard(item),
    );
  }

  Widget _buildRemovedCard(ShoppingItem item, Animation<double> animation) {
    return ScaleTransition(
      scale: animation,
      child: FadeTransition(
        opacity: animation,
        child: _buildCard(item, removing: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping grid'),
        actions: [
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addItem,
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AnimatedGrid(
                key: _gridKey,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.9,
                ),
                initialItemCount: _items.length,
                itemBuilder: (context, index, animation) =>
                    _buildAddedCard(_items[index], animation),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _items.isEmpty
                  ? 'Your shopping list is empty.'
                  : '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}