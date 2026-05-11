import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/repositories/kitchen_repository.dart';
import '../../data/dto/kitchen_ticket_dto.dart';

class KitchenPage extends StatefulWidget {
  const KitchenPage({super.key});

  @override
  State<KitchenPage> createState() => _KitchenPageState();
}

class _KitchenPageState extends State<KitchenPage> {
  final repo = KitchenRepository();
  List<KitchenTicketDTO> tickets = [];
  Timer? poller;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
    poller = Timer.periodic(const Duration(seconds: 4), (_) => load());
  }

  Future<void> load() async {
    final data = await repo.loadTickets();
    if (mounted) {
      setState(() {
        tickets = data;
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    poller?.cancel();
    super.dispose();
  }

  /* ---------------- MERGE ITEMS ---------------- */

  List<_MergedItem> mergeItems(KitchenTicketDTO ticket) {
    final Map<String, _MergedItem> map = {};

    for (final item in ticket.items) {
      final key = item.name;

      if (!map.containsKey(key)) {
        map[key] = _MergedItem(
          name: item.name,
          qty: 0,
          pendingIds: [],
          preparingIds: [],
        );
      }

      if (item.status == "PENDING") {
        map[key]!.pendingIds.add(item.id);
        map[key]!.qty += item.qty;
      } else if (item.status == "PREPARING") {
        map[key]!.preparingIds.add(item.id);
        map[key]!.qty += item.qty;
      }
    }

    return map.values.toList();
  }

  Widget itemRow(KitchenTicketDTO ticket, _MergedItem item) {
    final hasPending = item.pendingIds.isNotEmpty;
    final hasPreparing = item.preparingIds.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "${item.name} × ${item.qty}",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: hasPreparing ? Colors.orange : Colors.black,
              ),
            ),
          ),
          Row(
            children: [
              if (hasPending)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  onPressed: () async {
                    for (final id in item.pendingIds) {
                      await repo.setPreparing(id);
                    }
                    load();
                  },
                  child: const Text("Prep"),
                ),
              if (hasPreparing)
                const SizedBox(width: 6),
              if (hasPreparing)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  onPressed: () async {
                    for (final id in item.preparingIds) {
                      await repo.setDone(id);
                    }
                    load();
                  },
                  child: const Text("Done"),
                ),
            ],
          )
        ],
      ),
    );
  }

  Widget ticketCard(KitchenTicketDTO t) {
    final merged = mergeItems(t);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /* HEADER */
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Order ${t.orderId.substring(0, 6)}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text("Table ${t.tableNo ?? "-"}"),
                )
              ],
            ),

            const SizedBox(height: 10),
            const Divider(),

            /* ITEMS */
            ...merged.map((i) => itemRow(t, i)),

            const SizedBox(height: 10),
            const Divider(),

            /* ACTIONS */
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await repo.complete(t.id);
                      load();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: const Text("Complete"),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () async {
                    await repo.cancel(t.id, "Cancelled");
                    load();
                  },
                  child: const Text("Cancel"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (tickets.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            "🍳 No orders in kitchen",
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Kitchen Management")),
      body: ListView(
        children: tickets.map(ticketCard).toList(),
      ),
    );
  }
}

/* ---------------- HELPER CLASS ---------------- */

class _MergedItem {
  final String name;
  int qty;
  final List<String> pendingIds;
  final List<String> preparingIds;

  _MergedItem({
    required this.name,
    required this.qty,
    required this.pendingIds,
    required this.preparingIds,
  });
}