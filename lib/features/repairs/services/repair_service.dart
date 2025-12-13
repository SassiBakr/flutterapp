import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../models/repair.dart';

class RepairService {
  RepairService(this._api);
  final ApiClient _api;

  Future<List<Repair>> list({String? status, String? type}) async {
    final res = await _api.get('/repairs${_query(status, type)}');
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => Repair.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Repair> updateStatus(String id, String status) async {
    final res = await _api.patch('/repairs/$id/status', body: {'status': status});
    return Repair.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  String _query(String? status, String? type) {
    final params = <String, String>{};
    if (status != null) params['status'] = status;
    if (type != null) params['type'] = type;
    if (params.isEmpty) return '';
    return '?' + params.entries.map((e) => '${e.key}=${e.value}').join('&');
  }
}

