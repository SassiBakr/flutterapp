import 'dart:async';

import '../models/stats_models.dart';

abstract class StatsRepository {
  Future<StatsSnapshot> loadStats();
}

/// Version démo : données statiques.
/// Remplacez par un fetch Firebase/SQLite si besoin.
class FakeStatsRepository implements StatsRepository {
  @override
  Future<StatsSnapshot> loadStats() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return StatsSnapshot(
      repairs: [
        MonthlyRepairs(monthLabel: 'Jan', count: 42),
        MonthlyRepairs(monthLabel: 'Fév', count: 53),
        MonthlyRepairs(monthLabel: 'Mar', count: 61),
        MonthlyRepairs(monthLabel: 'Avr', count: 48),
        MonthlyRepairs(monthLabel: 'Mai', count: 72),
        MonthlyRepairs(monthLabel: 'Juin', count: 68),
      ],
      satisfaction: [
        CustomerSatisfaction(monthLabel: 'Jan', score: 82),
        CustomerSatisfaction(monthLabel: 'Fév', score: 84),
        CustomerSatisfaction(monthLabel: 'Mar', score: 79),
        CustomerSatisfaction(monthLabel: 'Avr', score: 86),
        CustomerSatisfaction(monthLabel: 'Mai', score: 90),
        CustomerSatisfaction(monthLabel: 'Juin', score: 88),
      ],
      interventionSplit: [
        InterventionSplit(type: 'Écran', percentage: 38),
        InterventionSplit(type: 'Batterie', percentage: 26),
        InterventionSplit(type: 'Carte mère', percentage: 14),
        InterventionSplit(type: 'Logiciel', percentage: 12),
        InterventionSplit(type: 'Divers', percentage: 10),
      ],
    );
  }
}

