import 'package:flutter/cupertino.dart';

import '../widgets/recent_activity_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Home'),
          ),
          SliverSafeArea(
            top: false,
            sliver: SliverList.list(
              children: [
                // Other home sections (balance, chart, …) go above this one.
                const SizedBox(height: 8),
                RecentActivitySection(
                  onSeeAll: () {
                    // TODO: route to the Activity tab / full list.
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
