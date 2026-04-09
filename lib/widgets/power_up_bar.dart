import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/app_state_provider.dart';
import '../utils/app_assets.dart';

class PowerUpBar extends ConsumerWidget {
  const PowerUpBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return const SizedBox.shrink();
    
    final int wands = profile.inventory['wand'] ?? 0;
    final int shields = profile.inventory['shield'] ?? 0;
    final int hourglasses = profile.inventory['hourglass'] ?? 0;

    if (wands == 0 && shields == 0 && hourglasses == 0) return const SizedBox.shrink();

    final activePower = ref.watch(activePowerUpProvider);

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.amber, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (wands > 0) _PowerButton(id: 'wand', asset: AppAssets.itemWand, count: wands, isActive: activePower == 'wand', color: Colors.pink),
            if (shields > 0) _PowerButton(id: 'shield', asset: AppAssets.itemShield, count: shields, isActive: activePower == 'shield', color: Colors.green),
            if (hourglasses > 0) _PowerButton(id: 'hourglass', asset: AppAssets.itemHourglass, count: hourglasses, isActive: activePower == 'hourglass', color: Colors.lightBlue),
          ],
        ),
      ),
    );
  }
}

class _PowerButton extends ConsumerStatefulWidget {
  final String id;
  final String asset;
  final int count;
  final bool isActive;
  final Color color;

  const _PowerButton({
    required this.id, 
    required this.asset, 
    required this.count, 
    required this.isActive,
    required this.color,
  });

  @override
  ConsumerState<_PowerButton> createState() => _PowerButtonState();
}

class _PowerButtonState extends ConsumerState<_PowerButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    if (widget.isActive) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_PowerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _ctrl.repeat(reverse: true);
      } else {
        _ctrl.stop();
        _ctrl.value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final current = ref.read(activePowerUpProvider);
        if (current == widget.id) {
          ref.read(activePowerUpProvider.notifier).state = null; // Desactivar
        } else {
          ref.read(activePowerUpProvider.notifier).state = widget.id; // Activar
          ref.read(sfxProvider.notifier).playIndependentSfx('audio/magic_wand.wav'); // Pequeño ping de activación
        }
      },
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: widget.isActive ? widget.color.withValues(alpha: 0.3) : Colors.transparent,
              shape: BoxShape.circle,
              boxShadow: widget.isActive ? [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.6 * _ctrl.value),
                  blurRadius: 15,
                  spreadRadius: 2
                )
              ] : [],
            ),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Padding(
                  padding: EdgeInsets.all(widget.isActive ? 4.0 + (4.0 * _ctrl.value) : 8.0),
                  child: SvgPicture.asset(widget.asset, width: 45, height: 45),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Text('${widget.count}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                )
              ],
            ),
          );
        }
      ),
    );
  }
}
