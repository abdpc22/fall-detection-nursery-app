import 'package:flutter/material.dart';
import '../style/AppColors.dart';

/// The screen every role lands on: a body that changes with a bottom
/// navigation bar. Each role page (admin, doctor...) just supplies its tabs.
class RoleShell extends StatefulWidget {
  final List<Widget> pages;
  final List<BottomNavigationBarItem> items;
  final int initialIndex;

  const RoleShell({
    super.key,
    required this.pages,
    required this.items,
    this.initialIndex = 0,
  });

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  late int _index = widget.initialIndex;

  @override
  void initState() {
    super.initState();
    assert(widget.pages.length == widget.items.length, 'one nav item per page');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        unselectedItemColor: AppColors.grayy,
        selectedItemColor: AppColors.bt,
        backgroundColor: AppColors.primary,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: widget.items,
      ),
    );
  }
}
