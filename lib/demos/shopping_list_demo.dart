import 'package:flutter/material.dart';

class ShoppingItem {
  const ShoppingItem(this.name, this.detail);
  final String name;
  final String detail;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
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
    _listKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );
    _textController.clear();
    setState(() {});
  }

  void _removeAt(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildRemovedRow(removed, animation),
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(item.name),
        subtitle: Text(item.detail),
        trailing: removing
            ? const Icon(Icons.close)
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  final index = _items.indexOf(item);
                  if (index != -1) _removeAt(index);
                },
              ),
      ),
    );
  }

  Widget _buildAddedRow(ShoppingItem item, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: _buildCard(item),
    );
  }

  Widget _buildRemovedRow(ShoppingItem item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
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
        title: const Text('Shopping list'),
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
            child: AnimatedList(
              key: _listKey,
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) =>
                  _buildAddedRow(_items[index], animation),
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