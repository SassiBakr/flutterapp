export const StatsService = {
  repairsByMonth: async () => [
    { month: 'Jan', count: 42 },
    { month: 'Fév', count: 53 },
    { month: 'Mar', count: 61 },
    { month: 'Avr', count: 48 },
    { month: 'Mai', count: 72 },
    { month: 'Juin', count: 68 },
  ],
  satisfaction: async () => [
    { month: 'Jan', score: 82 },
    { month: 'Fév', score: 84 },
    { month: 'Mar', score: 79 },
    { month: 'Avr', score: 86 },
    { month: 'Mai', score: 90 },
    { month: 'Juin', score: 88 },
  ],
  interventionsSplit: async () => [
    { type: 'Écran', percentage: 38 },
    { type: 'Batterie', percentage: 26 },
    { type: 'Carte mère', percentage: 14 },
    { type: 'Logiciel', percentage: 12 },
    { type: 'Divers', percentage: 10 },
  ],
  techniciansPerformance: async () => [
    { technician: 'Tech 1', score: 92 },
    { technician: 'Tech 2', score: 85 },
    { technician: 'Tech 3', score: 78 },
  ],
};

