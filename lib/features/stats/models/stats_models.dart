class MonthlyRepairs {
  MonthlyRepairs({required this.monthLabel, required this.count});
  final String monthLabel;
  final int count;
}

class CustomerSatisfaction {
  CustomerSatisfaction({required this.monthLabel, required this.score});
  final String monthLabel;
  final double score; // 0-100
}

class InterventionSplit {
  InterventionSplit({required this.type, required this.percentage});
  final String type;
  final double percentage;
}

class StatsSnapshot {
  StatsSnapshot({
    required this.repairs,
    required this.satisfaction,
    required this.interventionSplit,
  });

  final List<MonthlyRepairs> repairs;
  final List<CustomerSatisfaction> satisfaction;
  final List<InterventionSplit> interventionSplit;
}

