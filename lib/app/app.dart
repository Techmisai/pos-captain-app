import 'package:captain_app/features/kitchen/kitchen_page.dart';
import 'package:flutter/material.dart';
import 'theme/theme.dart';
import 'routes.dart';
import '../features/auth/auth_page.dart';
import '../features/tables/tables_page.dart';
import '../features/order/order_page.dart';

class CaptainApp extends StatefulWidget {
  const CaptainApp({super.key});

  @override
  State<CaptainApp> createState() => _CaptainAppState();
}

class _CaptainAppState extends State<CaptainApp> {
  AppRoute route = AppRoute.auth;
  String? tableNo;

  void onLoginSuccess(String role) {
    if (role == "kitchenUser") {
      setState(() => route = AppRoute.kitchen);
    } else {
      setState(() => route = AppRoute.tables);
    }
  }

  void openOrder(String table) {
    setState(() {
      tableNo = table;
      route = AppRoute.order;
    });
  }

  void backToTables() {
    setState(() => route = AppRoute.tables);
  }

  @override
  Widget build(BuildContext context) {
    Widget page;

    switch (route) {
      case AppRoute.auth:
        page = AuthPage(onLoginSuccess: onLoginSuccess);
        break;
      case AppRoute.tables:
        page = TablesPage(onOpenTable: openOrder);
        break;
      case AppRoute.order:
        page = OrderPage(tableNo: tableNo!, onBack: backToTables);
        break;
      case AppRoute.kitchen:
        page = const KitchenPage();
        break;
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: posTheme,
      home: page,
    );
  }
}