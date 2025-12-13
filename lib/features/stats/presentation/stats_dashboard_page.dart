import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/admin_guard.dart';
import '../models/stats_models.dart';
import '../viewmodels/stats_view_model.dart';

/// Dashboard d'administration des statistiques SAV.
///
/// Affiche des graphiques pour :
/// - Nombre de réparations par mois (graphique en barres)
/// - Taux de satisfaction client (graphique en lignes)
/// - Répartition des types d'interventions (graphique en camembert)
///
/// L'accès est protégé par [AdminGuard] pour les administrateurs uniquement.
class StatsDashboardPage extends StatelessWidget {
  const StatsDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        body: Consumer<StatsViewModel>(
          builder: (context, vm, _) {
            final snapshot = vm.snapshot;

            return RefreshIndicator(
              onRefresh: vm.loadStats,
              child: CustomScrollView(
                slivers: [
                  // En-tête avec titre
                  SliverToBoxAdapter(
                    child: _buildHeader(context, vm, snapshot),
                  ),

                  // Indicateur de chargement
                  if (vm.isLoading)
                    const SliverToBoxAdapter(
                      child: LinearProgressIndicator(),
                    ),

                  // Message d'erreur
                  if (vm.error != null)
                    SliverToBoxAdapter(
                      child: _buildErrorCard(context, vm.error!),
                    ),

                  // État vide
                  if (snapshot == null && !vm.isLoading)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(context),
                    ),

                  // Graphiques
                  if (snapshot != null) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: _SectionCard(
                          title: 'Nombre de réparations par mois',
                          icon: Icons.bar_chart,
                          child: SizedBox(
                            height: 280,
                            child: BarChart(_repairsChart(snapshot.repairs, context)),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: _SectionCard(
                          title: 'Taux de satisfaction client (%)',
                          icon: Icons.trending_up,
                          child: SizedBox(
                            height: 260,
                            child: LineChart(
                              _satisfactionChart(snapshot.satisfaction, context),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: _SectionCard(
                          title: 'Répartition des types d\'interventions',
                          icon: Icons.pie_chart,
                          child: SizedBox(
                            height: 280,
                            child: PieChart(
                              _splitChart(snapshot.interventionSplit, context),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  BarChartData _repairsChart(
    List<MonthlyRepairs> repairs,
    BuildContext context,
  ) {
    final bars = repairs
        .asMap()
        .entries
        .map(
          (entry) => BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.count.toDouble(),
                width: 18,
                borderRadius: BorderRadius.circular(6),
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        )
        .toList();

    return BarChartData(
      barGroups: bars,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(show: true, drawVerticalLine: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, _) {
              final idx = value.toInt();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  idx >= 0 && idx < repairs.length ? repairs[idx].monthLabel : '',
                  style: const TextStyle(fontSize: 12),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 30),
        ),
        rightTitles: const AxisTitles(),
        topTitles: const AxisTitles(),
      ),
    );
  }

  LineChartData _satisfactionChart(
    List<CustomerSatisfaction> satisfaction,
    BuildContext context,
  ) {
    final spots = satisfaction
        .asMap()
        .entries
        .map(
          (entry) => FlSpot(entry.key.toDouble(), entry.value.score),
        )
        .toList();

    return LineChartData(
      minY: 0,
      maxY: 100,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          barWidth: 4,
          color: Theme.of(context).colorScheme.tertiary,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.4),
          ),
        ),
      ],
      gridData: FlGridData(show: true),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, _) {
              final idx = value.toInt();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  idx >= 0 && idx < satisfaction.length
                      ? satisfaction[idx].monthLabel
                      : '',
                  style: const TextStyle(fontSize: 12),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 32),
        ),
        rightTitles: const AxisTitles(),
        topTitles: const AxisTitles(),
      ),
    );
  }

  PieChartData _splitChart(
    List<InterventionSplit> split,
    BuildContext context,
  ) {
    final colors = [
      Theme.of(context).colorScheme.primary,
      Theme.of(context).colorScheme.secondary,
      Theme.of(context).colorScheme.tertiary,
      Colors.teal,
      Colors.deepOrange,
    ];

    final sections = split.asMap().entries.map((entry) {
      final data = entry.value;
      final color = colors[entry.key % colors.length];
      return PieChartSectionData(
        title: '${data.percentage.toStringAsFixed(0)}%',
        value: data.percentage,
        color: color,
        radius: 70,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    }).toList();

    return PieChartData(
      sections: sections,
      sectionsSpace: 4,
      centerSpaceRadius: 48,
      borderData: FlBorderData(show: false),
    );
  }
}

  /// Construit l'en-tête du dashboard avec les statistiques globales.
  Widget _buildHeader(
    BuildContext context,
    StatsViewModel vm,
    StatsSnapshot? snapshot,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Statistiques SAV',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              IconButton(
                onPressed: vm.loadStats,
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualiser',
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ],
          ),
          if (snapshot != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _StatChip(
                  label: 'Total réparations',
                  value: snapshot.repairs
                      .fold<int>(0, (sum, r) => sum + r.count)
                      .toString(),
                  icon: Icons.build,
                ),
                const SizedBox(width: 12),
                _StatChip(
                  label: 'Satisfaction moy.',
                  value: snapshot.satisfaction.isEmpty
                      ? 'N/A'
                      : '${(snapshot.satisfaction.map((s) => s.score).reduce((a, b) => a + b) / snapshot.satisfaction.length).toStringAsFixed(0)}%',
                  icon: Icons.sentiment_satisfied,
                  color: Colors.green,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Construit une carte d'erreur Material 3.
  Widget _buildErrorCard(BuildContext context, String error) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit l'état vide quand il n'y a pas de données.
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.insights_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune donnée disponible',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Les statistiques apparaîtront ici une fois que des données seront disponibles.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Widget pour afficher une carte de section avec graphique.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.icon,
  });

  final String title;
  final Widget child;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Widget pour afficher une statistique avec icône.
class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

