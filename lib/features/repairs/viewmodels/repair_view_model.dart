import 'package:flutter/material.dart';

import '../models/repair.dart';
import '../services/repair_service.dart';

class RepairViewModel extends ChangeNotifier {
  RepairViewModel(this._service);
  final RepairService _service;

  List<Repair> repairs = [];
  bool loading = false;
  String? error;

  Future<void> load({String? status}) async {
    loading = true;
    notifyListeners();
    try {
      repairs = await _service.list(status: status);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus(String id, String status) async {
    await _service.updateStatus(id, status);
    await load(status: status);
  }
}

