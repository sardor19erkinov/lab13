import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 300,
              child: AnimatedAlign(
                alignment: _big ? Alignment.center : Alignment.centerLeft,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                child: AnimatedPadding(
                  padding: EdgeInsets.all(_big ? 16 : 4),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                    width: _big ? 220 : 100,
                    height: _big ? 220 : 100,
                    decoration: BoxDecoration(
                      color: _big ? Colors.teal : Colors.orange,
                      borderRadius: BorderRadius.circular(_big ? 48 : 8),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text(
                'Count: $_count',
                key: ValueKey(_count),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: TextStyle(
                  fontSize: _big ? 26 : 16,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                  color: _big ? Colors.teal : Colors.black87,
                ),
                child: const Text('Hello, motion!'),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          _big = !_big;
          _count++;
        }),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}