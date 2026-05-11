import 'dart:async';
import 'package:captain_app/data/api/settings_api.dart';
import 'package:captain_app/data/api/tables_api.dart';
import 'package:collection/collection.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:captain_app/data/api/menu_api.dart';
import 'package:captain_app/data/dto/display_order_item.dart';
import 'package:captain_app/data/dto/kitchen_summary_dto.dart';
import 'package:captain_app/data/dto/menu_item_dto.dart';
import 'package:flutter/material.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/dto/order_item_dto.dart';

class OrderPage extends StatefulWidget {
  final String? tableNo;
  final String? forcedOrderId;
  final bool isParcelMode;
  final VoidCallback onBack;

  const OrderPage({
    super.key,
    this.tableNo,
    this.forcedOrderId,
    this.isParcelMode = false,
    required this.onBack,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _repo = OrderRepository();

  String? orderId;
  bool loading = true;
  bool billRequested = false;
  bool orderLocked = false;
  bool busy = false;

  bool isPremiumTable = false;
  bool isParcelOrder = false;

  bool premiumPriceInclusive = false;
  bool parcelPriceInclusive = false;

  final Map<String, int> priceMemory = {};

  final settingsApi = SettingsApi();
  final tablesApi = TablesApi();
  final menuApi = MenuApi();

  List<OrderItemDTO> localItems = [];
  List<MenuItemDTO> menu = [];

  KitchenSummaryDTO? summary;

  int lastSentItemCount = 0;
  Timer? poller;

  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    await initialize();
    await loadMenu();
    startPolling();
  }

  Future<void> initialize() async {

    if (widget.forcedOrderId != null) {
      orderId = widget.forcedOrderId;
      isParcelOrder = widget.isParcelMode;
    }
    else {

      final order = await _repo.resolveOrder(widget.tableNo!);

      if (order == null) {
        setState(() => loading = false);
        return;
      }

      orderId = order.id;
      billRequested = order.status == "BILLING";

      orderLocked =
          order.status == "COMPLETED" ||
          order.status == "CANCELLED";

      isParcelOrder = false;
    }

    await loadTableInfo();
    await loadPricingSettings();

    final loadedItems = await _repo.loadItems(orderId!);

    setState(() {
      localItems = List.from(loadedItems);
      loading = false;
    });
  }

  Future<void> loadTableInfo() async {

    final res = await tablesApi.getTables();

    if (!res.success || res.data == null) return;

    final table = res.data!.firstWhereOrNull(
      (t) => t.name == widget.tableNo,
    );

    isPremiumTable = table?.isPremium ?? false;

    if (mounted) setState(() {});
  }

  Future<void> loadPricingSettings() async {

    final premium = await settingsApi.getBool("premiumPriceInclusive");
    final parcel = await settingsApi.getBool("parcelPriceInclusive");

    premiumPriceInclusive = premium.data ?? false;
    parcelPriceInclusive = parcel.data ?? false;

    setState(() {});
  }

  Future<void> loadMenu() async {

    final res = await menuApi.getMenu();

    if (res.success && res.data != null) {
      setState(() => menu = res.data!);
    }
  }

  void startPolling() {

    if (orderId == null) return;

    poller = Timer.periodic(const Duration(seconds: 2), (_) async {

      final s = await _repo.fetchKitchenSummary(orderId!);

      if (mounted) setState(() => summary = s);

    });
  }

  @override
  void dispose() {
    poller?.cancel();
    super.dispose();
  }

  List<OrderItemDTO> get visibleItems {

    if (isParcelOrder) {
      return localItems.where((e) => e.isParcelOrigin).toList();
    }

    return localItems.where((e) => !e.isParcelOrigin).toList();
  }

  List<DisplayOrderItem> get displayItems {

    final map = <String, DisplayOrderItem>{};

    for (final it in visibleItems) {

      final key = it.menuItemId;

      final cachedPrice = priceMemory[it.menuItemId] ?? it.price;

      if (map.containsKey(key)) {

        final existing = map[key]!;

        map[key] = DisplayOrderItem(
          id: existing.id,
          menuItemId: key,
          price: cachedPrice,
          name: it.name ?? getItemName(it),
          qty: existing.qty + it.qty,
        );

      } else {

        map[key] = DisplayOrderItem(
          id: it.id,
          menuItemId: key,
          price: cachedPrice,
          name: it.name ?? getItemName(it),
          qty: it.qty,
        );
      }
    }

    return map.values.toList();
  }

  Future<void> addItem(MenuItemDTO m) async {

    if (orderId == null || busy || orderLocked) return;

    busy = true;

    try {

      final existing = localItems.firstWhereOrNull(
        (e) =>
            e.menuItemId == m.id &&
            e.isParcelOrigin == isParcelOrder,
      );

      if (existing == null) {

        final price = resolvePrice(m);

        priceMemory[m.id] = price;

        await _repo.addItem(orderId!, m.id, isParcelOrder);

      }
      else {

        await _repo.changeItemQty(orderId!, existing.id, 1);

      }

      await refreshItems();

    } finally {

      busy = false;

      if (mounted) setState(() {});

    }
  }

  Future<void> changeQty(DisplayOrderItem item, int delta) async {

    if (orderId == null || busy || orderLocked) return;

    busy = true;

    try {

      if (delta == 1) {

        final existing = localItems.firstWhereOrNull(
          (e) =>
              e.menuItemId == item.menuItemId &&
              e.isParcelOrigin == isParcelOrder,
        );

        if (existing == null) {

          await _repo.addItem(orderId!, item.menuItemId, isParcelOrder);

        } else {

          await _repo.changeItemQty(orderId!, existing.id, 1);

        }

      }
      else {

        final real = localItems.firstWhereOrNull(
          (e) =>
              e.menuItemId == item.menuItemId &&
              e.isParcelOrigin == isParcelOrder,
        );

        if (real != null) {

          await _repo.changeItemQty(orderId!, real.id, -1);

        }

      }

      await refreshItems();

    } finally {

      busy = false;

      if (mounted) setState(() {});

    }
  }

  Future<void> fire() async {

    if (orderId == null || busy || orderLocked) return;

    final ok = await _repo.fireOrder(orderId!);

    if (ok) {
      lastSentItemCount = visibleItems.fold(0, (s, i) => s + i.qty);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? "Sent to kitchen" : "Nothing to send")),
    );

    setState(() {});
  }

  Future<void> generateBill() async {

    if (orderId == null) return;

    setState(() => loading = true);

    final ok = await _repo.generateBill(orderId!);

    if (!mounted) return;

    setState(() {

      loading = false;
      billRequested = ok;

    });

    if (ok) poller?.cancel();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? "Bill generated" : "Failed to generate bill")),
    );
  }

  Future<void> openReceipt() async {

    if (orderId == null) return;

    final uri = Uri.parse(
        "http://localhost:3000/order/$orderId/receipt?isPreview=true");

    if (!await launchUrl(uri, webOnlyWindowName: "_blank")) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unable to open receipt")),
        );
      }
    }
  }

  Future<void> openParcelOrder() async {

    if(orderId == null || busy) return;

    final parcel = await _repo.openParcelOrder(orderId!);

    if(parcel == null || !mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderPage(
          forcedOrderId: parcel.id,
          tableNo: widget.tableNo,
          isParcelMode: true,
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  bool get hasUnsentChanges {

    final currentCount = visibleItems.fold(0, (s, i) => s + i.qty);

    return currentCount != lastSentItemCount;
  }

  String getItemName(OrderItemDTO it) {

    final menuItem = menu.firstWhereOrNull((m) => m.id == it.menuItemId);

    return menuItem?.name ?? "Unknown Item";
  }

  int resolvePrice(MenuItemDTO m) {

    if (isPremiumTable && premiumPriceInclusive && m.premiumPrice != null) {
      return m.premiumPrice!;
    }

    if (isParcelOrder && parcelPriceInclusive && m.parcelPrice != null) {
      return m.parcelPrice!;
    }

    return m.price;
  }

  Future<void> refreshItems() async {

    if (orderId == null) return;

    final fresh = await _repo.loadItems(orderId!);

    if (!mounted) return;

    setState(() {

      localItems = fresh;
      rebuildPriceMemory();

    });
  }

  void rebuildPriceMemory() {

    if (priceMemory.isNotEmpty) return;

    for (final it in visibleItems) {

      if (!priceMemory.containsKey(it.menuItemId)) {

        priceMemory[it.menuItemId] = it.price;

      }
    }
  }

  Future<void> cancelOrder() async {

    if (orderId == null || busy) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Cancel Order"),
        content: const Text("Are you sure you want to cancel this order?"),
        actions: [
          TextButton(
            child: const Text("No"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Yes"),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final ok = await _repo.cancelOrder(orderId!);

    if (!mounted) return;

    if (ok) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order cancelled")),
      );

      widget.onBack();
    } 
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to cancel order")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final dItems = displayItems;

    if (billRequested && !isParcelOrder) {
      return buildBillGeneratedView(
        dItems,
        widget.tableNo ?? "",
        widget.onBack,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isParcelOrder
              ? "Parcel Order"
              : "Table ${widget.tableNo}",
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),

      body: Column(
        children: [

          if (orderLocked)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.red,
              child: const Text(
                "ORDER CLOSED",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          /// MAIN CONTENT
          Expanded(
            child: Row(
              children: [

                /// MENU PANEL
                Expanded(
                  flex: 2,
                  child: menu.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          itemCount: menu.length,
                          itemBuilder: (_, i) {

                            final m = menu[i];
                            final displayPrice = resolvePrice(m);

                            return ListTile(
                              title: Text(m.name),
                              trailing: Text("₹$displayPrice"),
                              onTap: billRequested || busy || orderLocked
                                  ? null
                                  : () => addItem(m),
                            );
                          },
                        ),
                ),

                /// ORDER PANEL
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [

                      /// ORDER ITEMS
                      Expanded(
                        child: dItems.isEmpty
                            ? const Center(child: Text("No items yet"))
                            : ListView.builder(
                                itemCount: dItems.length,
                                itemBuilder: (_, i) {

                                  final it = dItems[i];

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    child: Row(
                                      children: [

                                        /// ITEM NAME
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                it.name,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text("₹${it.price}"),
                                            ],
                                          ),
                                        ),

                                        /// MINUS
                                        IconButton(
                                          icon: const Icon(Icons.remove),
                                          onPressed: orderLocked
                                              ? null
                                              : () => changeQty(it, -1),
                                        ),

                                        /// QTY
                                        SizedBox(
                                          width: 30,
                                          child: Center(
                                            child: Text(
                                              "${it.qty}",
                                              style: const TextStyle(fontSize: 16),
                                            ),
                                          ),
                                        ),

                                        /// PLUS
                                        IconButton(
                                          icon: const Icon(Icons.add),
                                          onPressed: orderLocked
                                              ? null
                                              : () => changeQty(it, 1),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),

                      /// ADD PARCEL BUTTON
                      if (!isParcelOrder && !billRequested)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                              onPressed: orderLocked ? null : openParcelOrder,
                              child: const Text(
                                "+ ADD PARCEL",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                      /// SEND TO KITCHEN
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: orderLocked
                                ? null
                                : (hasUnsentChanges ? fire : null),
                            child: const Text("SEND TO KITCHEN"),
                          ),
                        ),
                      ),

                      /// GENERATE BILL
                      if (!isParcelOrder && !billRequested)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: orderLocked ? null : generateBill,
                              child: const Text("GENERATE BILL"),
                            ),
                          ),
                        ),

                        if (!billRequested)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: cancelOrder,
                                child: const Text("CANCEL ORDER"),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget buildBillGeneratedView(
      List<DisplayOrderItem> dItems,
      String tableNo,
      VoidCallback onBack) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Table $tableNo"),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
      ),
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            color: Colors.green,
            child: const Text(
              "BILL GENERATED",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: dItems.length,
              itemBuilder: (_, i) {

                final it = dItems[i];

                return ListTile(
                  title: Text(it.name),
                  trailing: Text("₹${it.price} x ${it.qty}"),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: openReceipt,
              child: const Text("VIEW RECEIPT"),
            ),
          )
        ],
      ),
    );
  }
}