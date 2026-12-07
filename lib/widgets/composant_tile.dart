import 'package:flutter/material.dart';

import '../models/composant.dart';
import '../theme/app_theme.dart';

/// Icône associée à chaque type d'équipement.
IconData iconeComposant(TypeComposant type) => switch (type) {
      TypeComposant.panneau => Icons.solar_power_outlined,
      TypeComposant.onduleur => Icons.electrical_services_outlined,
      TypeComposant.structure => Icons.roofing_outlined,
      TypeComposant.protection => Icons.shield_outlined,
      TypeComposant.compteur => Icons.speed_outlined,
    };

/// Vignette d'un équipement dans la grille.
/// GestureDetector : appui simple → détail, double appui → favori.
class ComposantTile extends StatefulWidget {
  final Composant composant;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;

  const ComposantTile({
    super.key,
    required this.composant,
    required this.onTap,
    required this.onDoubleTap,
  });

  @override
  State<ComposantTile> createState() => _ComposantTileState();
}

class _ComposantTileState extends State<ComposantTile> {
  bool _enfonce = false; // retour visuel immédiat pendant l'appui

  void _setEnfonce(bool valeur) {
    if (_enfonce != valeur) setState(() => _enfonce = valeur);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.composant;
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: (_) => _setEnfonce(true),
      onTapUp: (_) => _setEnfonce(false),
      onTapCancel: () => _setEnfonce(false),
      onTap: widget.onTap,
      onDoubleTap: widget.onDoubleTap,
      child: AnimatedScale(
        scale: _enfonce ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.favori ? AppColors.secondary : AppColors.border),
            boxShadow: AppShadows.soft,
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: 'composant-${c.id}',
                        child: _VisuelComposant(composant: c),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Icon(
                          c.favori ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(c.favori),
                          size: 20,
                          color: c.favori ? AppColors.secondary : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                c.type.libelle,
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                c.nomComplet,
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                '× ${c.quantite}',
                style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Photo de l'équipement si elle existe, sinon une icône sur fond gris clair.
class _VisuelComposant extends StatelessWidget {
  final Composant composant;
  const _VisuelComposant({required this.composant});

  @override
  Widget build(BuildContext context) {
    final icone = Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Icon(iconeComposant(composant.type), size: 40, color: AppColors.primary),
      ),
    );

    if (composant.image == null) return icone;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        composant.image!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => icone,
      ),
    );
  }
}
