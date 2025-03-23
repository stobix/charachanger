import 'package:flutter/material.dart';

class TabData {
  final Widget title; // Changed from String to Widget
  final Widget content;

  TabData({required this.title, required this.content});
}

class TabbedScrollableWidget extends StatefulWidget {
  final List<TabData> tabs;

  const TabbedScrollableWidget({
    super.key,
    required this.tabs,
  });

  @override
  State<TabbedScrollableWidget> createState() => _TabbedScrollableWidgetState();
}

class _TabbedScrollableWidgetState extends State<TabbedScrollableWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: widget.tabs.map((tab) => Tab(child: tab.title)).toList(), // Updated to use Widget
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: widget.tabs.map((tab) => tab.content).toList(),
          ),
        ),
      ],
    );
  }
}
