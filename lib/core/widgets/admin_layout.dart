import 'package:flutter/material.dart';
import '../../core/widgets/app_sidebar.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;
  const AdminLayout({Key? key, required this.child}) : super(key: key);

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int _getSelectedIndex(BuildContext context) {
    // Basic mapping based on current route
    // In a real app, you might parse GoRouterState to find the exact match
    return 0; // Default to Dashboard
  }

  void _onDestinationSelected(int index) {
    // Navigation logic here using context.go()
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: _getSelectedIndex(context),
            onDestinationSelected: _onDestinationSelected,
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
