import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/production.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

const TextStyle _styleAxe = TextStyle(fontSize: 11, color: AppColors.textSecondary);

/// Libellé de l'axe horizontal : jour de la semaine (7 j) ou date (30 j).
String _libelleJour(List<ProductionJour> jours, int index) =>
    jours.length <= 7 ? Fmt.jourCourt(jours[index].date) : Fmt.jourMois(jours[index].date);

/// Courbes « Production » (vert) et « Consommation » (gris pointillé).
class ProductionLineChart extends StatelessWidget {
  final List<ProductionJour> jours;

  const ProductionLineChart({super.key, required this.jours});

  @override
  Widget build(BuildContext context) {
    final maximum = jours.fold<double>(
      1,
      (m, j) => math.max(m, math.max(j.energieKwh, j.consommationKwh)),
    );
    final maxY = (maximum * 1.2).ceilToDouble();
    final pas = jours.length > 10 ? (jours.length / 6).ceil() : 1;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (jours.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (value) => FlLine(color: AppColors.border, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: maxY / 4,
              getTitlesWidget: (value, meta) => Text(value.toStringAsFixed(0), style: _styleAxe),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= jours.length || i % pas != 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_libelleJour(jours, i), style: _styleAxe),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < jours.length; i++) FlSpot(i.toDouble(), jours[i].energieKwh),
            ],
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.secondary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.secondary.withValues(alpha: 0.30),
                  AppColors.secondary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          LineChartBarData(
            spots: [
              for (var i = 0; i < jours.length; i++)
                FlSpot(i.toDouble(), jours[i].consommationKwh),
            ],
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.consumption,
            barWidth: 2,
            dashArray: [6, 4],
            dotData: FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

/// Histogramme générique (production 7 jours, économies…).
/// La dernière barre (aujourd'hui) est mise en avant en vert foncé.
class BarresChart extends StatelessWidget {
  final List<ProductionJour> jours;
  final double Function(ProductionJour jour) valeur;

  const BarresChart({super.key, required this.jours, required this.valeur});

  @override
  Widget build(BuildContext context) {
    final valeurs = jours.map(valeur).toList();
    final maximum = valeurs.fold<double>(0.1, (m, v) => math.max(m, v));
    final maxY = maximum * 1.15;
    final pas = jours.length > 10 ? (jours.length / 6).ceil() : 1;
    final largeur = jours.length > 10 ? 6.0 : 18.0;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= jours.length || i % pas != 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_libelleJour(jours, i), style: _styleAxe),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < jours.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: valeurs[i],
                  width: largeur,
                  color: i == jours.length - 1
                      ? AppColors.primary
                      : AppColors.secondary.withValues(alpha: 0.55),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Petite légende colorée sous un graphique.
class ChartLegend extends StatelessWidget {
  final Color couleur;
  final String libelle;
  final bool pointille;

  const ChartLegend({
    super.key,
    required this.couleur,
    required this.libelle,
    this.pointille = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: pointille ? 2 : 4,
          decoration: BoxDecoration(
            color: couleur,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(libelle, style: _styleAxe),
      ],
    );
  }
}
