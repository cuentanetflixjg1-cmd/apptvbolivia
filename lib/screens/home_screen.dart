import 'package:flutter/material.dart';

import '../models/channel.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Channel>> _channels = loadChannels();

  void _open(Channel c) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlayerScreen(channel: c)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _BoliviaFlag(),
                  const SizedBox(width: 16),
                  Text('TV Bolivia',
                      style: Theme.of(context).textTheme.headlineLarge),
                ],
              ),
              const SizedBox(height: 4),
              Text('Señal abierta en vivo',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 32),
              Expanded(
                child: FutureBuilder<List<Channel>>(
                  future: _channels,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snap.hasError || (snap.data?.isEmpty ?? true)) {
                      return Center(
                        child: FilledButton(
                          autofocus: true,
                          onPressed: () =>
                              setState(() => _channels = loadChannels()),
                          child: const Text('No se pudo cargar. Reintentar'),
                        ),
                      );
                    }
                    final list = snap.data!;
                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 320,
                        childAspectRatio: 16 / 10,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                      ),
                      itemCount: list.length,
                      itemBuilder: (_, i) => _ChannelCard(
                        channel: list[i],
                        autofocus: i == 0,
                        onSelect: () => _open(list[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bandera de Bolivia: rojo, amarillo y verde en franjas horizontales.
class _BoliviaFlag extends StatelessWidget {
  const _BoliviaFlag();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: 54,
        height: 36,
        child: Column(
          children: const [
            Expanded(child: ColoredBox(color: Color(0xFFD52B1E), child: SizedBox.expand())),
            Expanded(child: ColoredBox(color: Color(0xFFF9E300), child: SizedBox.expand())),
            Expanded(child: ColoredBox(color: Color(0xFF007934), child: SizedBox.expand())),
          ],
        ),
      ),
    );
  }
}

class _ChannelCard extends StatefulWidget {
  const _ChannelCard({
    required this.channel,
    required this.onSelect,
    this.autofocus = false,
  });

  final Channel channel;
  final VoidCallback onSelect;
  final bool autofocus;

  @override
  State<_ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends State<_ChannelCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _focused ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: Material(
        color: widget.channel.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: _focused ? Colors.white : Colors.transparent,
            width: 4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          autofocus: widget.autofocus,
          onFocusChange: (f) => setState(() => _focused = f),
          onTap: widget.onSelect,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.live_tv, size: 48, color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    widget.channel.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
