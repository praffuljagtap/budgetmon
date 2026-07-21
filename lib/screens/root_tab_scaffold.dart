import 'package:flutter/cupertino.dart';

import 'activity_screen.dart';
import 'add_entry_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';

/// The app's root shell: a Cupertino bottom tab bar that hosts each top-level
/// screen. New tabs are added by appending a [BottomNavigationBarItem] and a
/// matching case in [tabBuilder].
///
/// The center item (index [_addTabIndex]) is not a real tab: tapping it opens
/// the "add entry" modal instead of switching pages. A [CupertinoTabController]
/// lets us intercept that tap and snap the selection back to the current tab.
class RootTabScaffold extends StatefulWidget {
  const RootTabScaffold({super.key});

  @override
  State<RootTabScaffold> createState() => _RootTabScaffoldState();
}

class _RootTabScaffoldState extends State<RootTabScaffold> {
  /// The "+" item's position in the tab bar — a pseudo-tab that opens a modal.
  static const int _addTabIndex = 2;

  final CupertinoTabController _controller = CupertinoTabController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    if (index == _addTabIndex) {
      // Not a page — keep the current tab selected and present the modal on
      // the root navigator so it covers the tab bar. A sheet route stops short
      // of the top, showing the tab behind it (the iOS create-flow style).
      _controller.index = _lastRealIndex;
      Navigator.of(context, rootNavigator: true).push(
        CupertinoSheetRoute<void>(
          showDragHandle: true,
          scrollableBuilder: (context, scrollController) =>
              AddEntryScreen(scrollController: scrollController),
        ),
      );
    } else {
      _lastRealIndex = index;
    }
  }

  /// The last genuine tab shown, so tapping "+" can restore it.
  int _lastRealIndex = 0;

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      controller: _controller,
      tabBar: CupertinoTabBar(
        onTap: _onTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.list_bullet),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.add_circled),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_bar),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 1:
            return CupertinoTabView(
              builder: (context) => const ActivityScreen(),
            );
          case 3:
            return CupertinoTabView(
              builder: (context) => const InsightsScreen(),
            );
          case 4:
            return CupertinoTabView(
              builder: (context) => const SettingsScreen(),
            );
          case _addTabIndex:
            // Never displayed: the tap handler reroutes to a modal and resets
            // the selection. A lightweight placeholder keeps the builder total.
            return const SizedBox.shrink();
          case 0:
          default:
            return CupertinoTabView(
              builder: (context) => const HomeScreen(),
            );
        }
      },
    );
  }
}
