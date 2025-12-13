import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/network/api_client.dart';
import 'features/offers/data/offer_repository.dart';
import 'features/offers/presentation/offer_admin_page.dart';
import 'features/offers/viewmodels/offer_view_model.dart';
import 'features/home/presentation/home_hub_page.dart';
import 'features/auth/services/auth_service.dart';
import 'features/auth/viewmodels/auth_view_model.dart';
import 'features/repairs/services/repair_service.dart';
import 'features/repairs/viewmodels/repair_view_model.dart';
import 'features/stats/data/stats_repository.dart';
import 'features/stats/presentation/stats_dashboard_page.dart';
import 'features/stats/viewmodels/stats_view_model.dart';

void main() {
  runApp(const SavApp());
}

class SavApp extends StatelessWidget {
  const SavApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiClient();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              OfferViewModel(InMemoryOfferRepository())..loadOffers(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(AuthService(api)),
        ),
        ChangeNotifierProvider(
          create: (_) => RepairViewModel(RepairService(api)),
        ),
        ChangeNotifierProvider(
          create: (_) => StatsViewModel(FakeStatsRepository())..loadStats(),
        ),
      ],
      child: MaterialApp(
        title: 'SAV Admin',
        theme: AppTheme.light,
        home: const AdminShell(),
      ),
    );
  }
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _currentIndex = 0;
  final bool _isAdmin = true; // à remplacer par un vrai contrôle d'accès

  final List<Widget> _pages = const [
    HomeHubPage(),
    OfferAdminPage(),
    StatsDashboardPage(),
  ];

  final List<String> _titles = const [
    'Hub',
    'Offres & promotions',
    'Statistiques SAV',
  ];

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Accès réservé aux administrateurs.',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Hub',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_offer_outlined),
            selectedIcon: Icon(Icons.local_offer),
            label: 'Offres',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}
