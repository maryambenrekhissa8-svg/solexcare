import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Nombre qui « compte » jusqu'à sa valeur à l'affichage (animation légère).
class AnimatedValue extends StatelessWidget {
  final double valeur;
  final int decimales;
  final TextStyle? style;

  const AnimatedValue({
    super.key,
    required this.valeur,
    this.decimales = 1,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: valeur),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(Fmt.nombre(v, decimales: decimales), style: style),
    );
  }
}
