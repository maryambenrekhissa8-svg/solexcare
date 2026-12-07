import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'animated_value.dart';
import 'app_card.dart';

/// Carte d'indicateur : icône, valeur animée, unité, libellé et tendance optionnelle.
class StatCard extends StatelessWidget {
  final IconData icone;
  final String libelle;
  final double valeur;
  final String unite;
  final int decimales;
  final Color couleur;
  final double? tendance; // en %, positif = hausse

  const StatCard({
    super.key,
    required this.icone,
    required this.libelle,
    required this.valeur,
    required this.unite,
    this.decimales = 1,
    this.couleur = AppColors.primary,
    this.tendance,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icone, color: couleur, size: 20),
              ),
              const Spacer(),
              if (tendance != null) _ChipTendance(valeur: tendance!),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: AnimatedValue(
                  valeur: valeur,
                  decimales: decimales,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: 4),
              Text(unite, style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            libelle,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ChipTendance extends StatelessWidget {
  final double valeur;
  const _ChipTendance({required this.valeur});

  @override
  Widget build(BuildContext context) {
    final hausse = valeur >= 0;
    final couleur = hausse ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(hausse ? Icons.trending_up : Icons.trending_down, size: 14, color: couleur),
          const SizedBox(width: 2),
          Text(
            '${Fmt.nombre(valeur.abs(), decimales: 0)} %',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: couleur),
          ),
        ],
      ),
    );
  }
}
