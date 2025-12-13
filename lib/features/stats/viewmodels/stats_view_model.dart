import 'package:flutter/material.dart';

import '../data/stats_repository.dart';
import '../models/stats_models.dart';

class StatsViewModel extends ChangeNotifier {
  StatsViewModel(this._repository);

  final StatsRepository _repository;

  bool isLoading = false;
  String? error;
  StatsSnapshot? snapshot;

  Future<void> loadStats() async {
    isLoading = true;
    notifyListeners();
    try {
      snapshot = await _repository.loadStats();
      error = null;
    } catch (e) {
      error = 'Impossible de charger les stats : $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

