import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/repositories/tables_repository.dart';
import '../../data/dto/table_dto.dart';

class TablesPage extends StatefulWidget {
  final Function(String) onOpenTable;
  const TablesPage({super.key, required this.onOpenTable});

  @override
  State<TablesPage> createState() => _TablesPageState();
}

class _TablesPageState extends State<TablesPage> {
  final _repo = TablesRepository();

  bool loading = true;
  String? error;

  List<TableDTO> tables = [];
  Map<String, List<TableDTO>> groupedTables = {};

  List<String> categories = ["All"];
  String selectedCategory = "All";

  Timer? poller;

  @override
  void initState() {
    super.initState();
    loadTables(initial: true);
    startPolling();
  }

  @override
  void dispose() {
    poller?.cancel();
    super.dispose();
  }

  // ================= GROUP TABLES =================

  void buildGroups(List<TableDTO> list) {
    groupedTables.clear();

    for (final t in list) {
      final key = (t.categoryName ?? "OTHERS").toUpperCase();
      groupedTables.putIfAbsent(key, () => []).add(t);
    }

    // build category tabs
    categories = ["All", ...groupedTables.keys];

    if (!categories.contains(selectedCategory)) {
      selectedCategory = "All";
    }
  }

  Map<String, List<TableDTO>> get visibleGroups {
    if (selectedCategory == "All") return groupedTables;
    return {selectedCategory: groupedTables[selectedCategory] ?? []};
  }

  // ================= POLLING =================

  void startPolling() {
    poller = Timer.periodic(const Duration(seconds: 3), (_) {
      loadTables();
    });
  }

  Future<void> loadTables({bool initial = false}) async {
    if (initial) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    final res = await _repo.fetchTables();
    if (!mounted) return;

    if (res.success && res.data != null) {
      if (initial) {
        buildGroups(res.data!);
        setState(() {
          tables = res.data!;
          loading = false;
        });
      } else {
        updateTableDiff(res.data!);
      }
    } else if (initial) {
      setState(() {
        error = res.message ?? "Failed to load tables";
        loading = false;
      });
    }
  }

  void updateTableDiff(List<TableDTO> incoming) {
    bool changed = false;

    final currentMap = {for (var t in tables) t.name: t};

    for (final newTable in incoming) {
      final old = currentMap[newTable.name];
      if (old == null || old.status != newTable.status) {
        changed = true;
        break;
      }
    }

    if (changed) {
      buildGroups(incoming);
      setState(() => tables = incoming);
    }
  }

  // ================= UI =================

  Color statusColor(String status) {
    switch (status) {
      case 'FREE':
        return Colors.green;
      case 'OCCUPIED':
        return Colors.red;
      case 'BILLING':
        return Colors.orange;
      case 'MAINTENANCE':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Widget buildTabs() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (_, i) {
          final cat = categories[i];
          final selected = cat == selectedCategory;

          return GestureDetector(
            onTap: () => setState(() => selectedCategory = cat),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: selected ? Colors.green : Colors.grey[850],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(cat, style: const TextStyle(color: Colors.white)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildTableCard(TableDTO t) {
    return GestureDetector(
      onTap: () => widget.onOpenTable(t.name),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: statusColor(t.status), width: 5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  t.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                if (t.hasParcel)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      "PARCEL",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(t.status, style: TextStyle(color: statusColor(t.status), fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget buildCategorySection(String category, List<TableDTO> tables) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 10),
          child: Text("$category (${tables.length})",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: tables.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
          ),
          itemBuilder: (_, i) => buildTableCard(tables[i]),
        ),
      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tables")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : RefreshIndicator(
                  onRefresh: () => loadTables(initial: true),
                  child: ListView(
                    children: [
                      const SizedBox(height: 8),
                      buildTabs(),
                      ...visibleGroups.entries
                          .map((e) => buildCategorySection(e.key, e.value))
                          ,
                    ],
                  ),
                ),
    );
  }
}