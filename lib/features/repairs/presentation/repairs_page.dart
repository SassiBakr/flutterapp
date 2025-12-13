import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/repair_view_model.dart';
import 'repair_detail_page.dart';

class RepairsPage extends StatefulWidget {
  const RepairsPage({super.key});

  @override
  State<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends State<RepairsPage> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RepairViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RepairViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suivi des réparations'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _statusFilter,
            onSelected: (value) {
              setState(() => _statusFilter = value == 'ALL' ? null : value);
              vm.load(status: value == 'ALL' ? null : value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'ALL', child: Text('Toutes')),
              PopupMenuItem(value: 'PENDING', child: Text('En attente')),
              PopupMenuItem(value: 'IN_PROGRESS', child: Text('En cours')),
              PopupMenuItem(value: 'DONE', child: Text('Terminées')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => vm.load(status: _statusFilter),
        child: ListView.builder(
          itemCount: vm.repairs.length,
          itemBuilder: (context, index) {
            final repair = vm.repairs[index];
            return ListTile(
              leading: Icon(
                Icons.build,
                color: _statusColor(repair.status),
              ),
              title: Text(repair.title),
              subtitle: Text(repair.status),
              trailing: IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RepairDetailPage(repairId: repair.id, repair: repair),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'DONE':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

