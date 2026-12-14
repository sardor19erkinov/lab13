import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final page = switch (_tab) {
      0 => const Inbox(key: ValueKey('inbox')),
      1 => const Starred(key: ValueKey('starred')),
      _ => const OnboardingTab(key: ValueKey('onboarding')),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: page,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.swipe), label: 'Onboarding'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

class OnboardingTab extends StatefulWidget {
  const OnboardingTab({super.key});

  @override
  State<OnboardingTab> createState() => _OnboardingTabState();
}

class _OnboardingTabState extends State<OnboardingTab> {
  int _step = 0;
  bool _reverse = false;

  static const _steps = <(String, String)>[
    ('Welcome', 'Swipe or tap Next to move forward along the horizontal axis.'),
    ('Shared axis', 'Outgoing content slides out while incoming content slides in.'),
    ('All set', 'Try opening the modal dialog below using FadeScaleTransition.'),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _steps[_step];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: PageTransitionSwitcher(
                duration: const Duration(milliseconds: 400),
                reverse: _reverse,
                transitionBuilder: (child, primary, secondary) =>
                    SharedAxisTransition(
                  animation: primary,
                  secondaryAnimation: secondary,
                  transitionType: SharedAxisTransitionType.horizontal,
                  child: child,
                ),
                child: Card(
                  key: ValueKey(_step),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Step ${_step + 1} of 3: ${current.$1}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(current.$2, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step > 0
                    ? () => setState(() {
                          _reverse = true;
                          _step--;
                        })
                    : null,
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: _step < 2
                    ? () => setState(() {
                          _reverse = false;
                          _step++;
                        })
                    : null,
                child: const Text('Next'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: () => showModal(
              context: context,
              configuration: const FadeScaleTransitionConfiguration(),
              builder: (context) => AlertDialog(
                title: const Text('Fade scale modal'),
                content: const Text(
                  'This dialog uses showModal with FadeScaleTransitionConfiguration.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            child: const Text('Open fade-scale dialog'),
          ),
        ],
      ),
    );
  }
}