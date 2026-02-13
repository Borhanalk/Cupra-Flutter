import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'app_navbar.dart';
import 'app_drawer.dart';

class AppLayout extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool showSearch;
  final TextEditingController? searchController;
  final VoidCallback? onSearchChanged;
  final bool showNavbar;

  const AppLayout({
    super.key,
    required this.child,
    this.title,
    this.showSearch = false,
    this.searchController,
    this.onSearchChanged,
    this.showNavbar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: showNavbar
          ? AppNavbar(
              title: title,
              showSearch: showSearch,
              searchController: searchController,
              onSearchChanged: onSearchChanged,
            )
          : null,
      body: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: child,
      ),
    );
  }
}
