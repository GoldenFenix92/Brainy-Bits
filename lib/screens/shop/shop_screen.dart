import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_provider.dart';
import '../../utils/app_assets.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> with TickerProviderStateMixin {
  late final AnimationController _bumpController;

  @override
  void initState() {
    super.initState();
    _bumpController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _bumpController.dispose();
    super.dispose();
  }

  void _buyItem(String itemId, int price) {
    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile == null) return;

    final profilesNotifier = ref.read(profilesProvider.notifier);
    final sfx = ref.read(sfxProvider.notifier);

    bool success = profilesNotifier.buyItem(activeProfile.id, itemId, price, 1);
    
    if (success) {
      // Compra exitosa
      sfx.playIndependentSfx('audio/compra_realizada.wav');
      // Actualizar el proveedor activo
      ref.read(activeProfileProvider.notifier).state = ref
          .read(profilesProvider)
          .firstWhere((p) => p.id == activeProfile.id);
          
      _bumpController.forward(from: 0.0);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('¡Artículo añadido a tu inventario!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Sin dinero
      sfx.playIndependentSfx('audio/compra_rechazada.wav');
      
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: const Text('¡No tienes suficientes monedas!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(activeProfileProvider);

    return Scaffold(
      backgroundColor: Colors.purple.shade900,
      appBar: AppBar(
        title: const Text('Tienda Mágica', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.purple.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade800, Colors.deepPurple.shade900],
          ),
        ),
        child: profile == null
            ? const Center(child: Text("Selecciona un perfil primero", style: TextStyle(color: Colors.white)))
            : Column(
                children: [
                  // Billetera deslumbrante
                  Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade300,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 1.0, end: 1.2).animate(
                        CurvedAnimation(parent: _bumpController, curve: Curves.elasticOut),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(AppAssets.uiCoinGoldFront, width: 50, height: 50),
                          const SizedBox(width: 16),
                          Text(
                            '${profile.coins}',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Colors.blueGrey,
                              shadows: [
                                Shadow(color: Colors.white, blurRadius: 10)
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Expanded(child: SizedBox()),

                  // Artículos
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _ShopItemCard(
                          name: 'Reloj de Arena',
                          svgAsset: AppAssets.itemHourglass,
                          price: 10,
                          color: Colors.lightBlue,
                          owned: profile.inventory['hourglass'] ?? 0,
                          onBuy: () => _buyItem('hourglass', 10),
                        ),
                        _ShopItemCard(
                          name: 'Escudo Protector',
                          svgAsset: AppAssets.itemShield,
                          price: 15,
                          color: Colors.green,
                          owned: profile.inventory['shield'] ?? 0,
                          onBuy: () => _buyItem('shield', 15),
                          isFeatured: true,
                        ),
                        _ShopItemCard(
                          name: 'Varita Mágica',
                          svgAsset: AppAssets.itemWand,
                          price: 20,
                          color: Colors.pink,
                          owned: profile.inventory['wand'] ?? 0,
                          onBuy: () => _buyItem('wand', 20),
                        ),
                      ],
                    ),
                  ),
                  
                  const Expanded(child: SizedBox()),
                ],
              ),
      ),
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  final String name;
  final String svgAsset;
  final int price;
  final Color color;
  final int owned;
  final VoidCallback onBuy;
  final bool isFeatured;

  const _ShopItemCard({
    required this.name,
    required this.svgAsset,
    required this.price,
    required this.color,
    required this.owned,
    required this.onBuy,
    this.isFeatured = false,
  });

  @override
  Widget build(BuildContext context) {
    final scale = isFeatured ? 1.05 : 0.95;

    return Transform.scale(
      scale: scale,
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color, width: isFeatured ? 4 : 2),
          gradient: LinearGradient(
              colors: [Colors.white, color.withValues(alpha: 0.1)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.5),
              blurRadius: isFeatured ? 20 : 10,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Cantidad en inventario
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Tienes: $owned',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Ícono Brillante
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 15, spreadRadius: 5)
                ]
              ),
              child: SvgPicture.asset(svgAsset, width: 65, height: 65),
            ),
            const SizedBox(height: 12),
            // Título
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.blueGrey.shade800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Botón Comprar
            GestureDetector(
              onTap: onBuy,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(AppAssets.uiCoinGoldFront, width: 20, height: 20),
                    const SizedBox(width: 4),
                    Text(
                      '$price',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
