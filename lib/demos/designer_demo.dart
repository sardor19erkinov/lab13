import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with TickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  late final AnimationController _likeController =
      AnimationController(vsync: this);

  bool _liked = false;
  StateMachineController? _riveController;
  SMIInput<bool>? _riveInput;

  @override
  void dispose() {
    _lottie.dispose();
    _likeController.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _likeController.forward();
    } else {
      _likeController.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final smName = artboard.stateMachines.isNotEmpty
        ? artboard.stateMachines.first.name
        : 'State Machine 1';
    final controller = StateMachineController.fromArtboard(artboard, smName);
    if (controller == null) return;
    artboard.addController(controller);
    _riveController = controller;

    for (final input in controller.inputs) {
      final found = controller.findInput<bool>(input.name);
      if (found != null) {
        _riveInput = found;
        break;
      }
    }
    setState(() {});
  }

  void _driveRiveInput() {
    final input = _riveInput;
    if (input is SMITrigger) {
      input.fire();
    } else if (input != null) {
      setState(() => input.value = !input.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          Lottie.asset(
            'assets/lottie/success.json',
            controller: _lottie,
            height: 180,
            onLoaded: (composition) {
              _lottie
                ..duration = composition.duration
                ..forward();
            },
            errorBuilder: (context, error, stackTrace) => const SizedBox(
              height: 120,
              child: Center(
                child: Text('Add assets/lottie/success.json to preview'),
              ),
            ),
          ),
          FilledButton(
            onPressed: () => _lottie.forward(from: 0),
            child: const Text('Play again'),
          ),
          const SizedBox(height: 24),
          const Text('Lottie like button (tap to play forward / reverse)'),
          Center(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/like.json',
                controller: _likeController,
                height: 120,
                onLoaded: (composition) {
                  _likeController.duration = composition.duration;
                },
                errorBuilder: (context, error, stackTrace) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Icon(
                    _liked ? Icons.favorite : Icons.favorite_border,
                    color: _liked ? Colors.red : Colors.grey,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/demo.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: _riveInput == null ? null : _driveRiveInput,
            child: Text(
              _riveInput == null
                  ? 'No bool/trigger input found'
                  : 'Trigger ${_riveInput!.name}',
            ),
          ),
        ],
      ),
    );
  }
}