import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/features/assistant/views/assistant_screen.dart';
import 'package:boarding_house_finder/features/auth/view_models/auth_view_model.dart';
import 'package:boarding_house_finder/features/favorites/view_models/favorites_view_model.dart';
import 'package:boarding_house_finder/features/favorites/views/favorites_screen.dart';
import 'package:boarding_house_finder/features/listings/view_models/listings_view_model.dart';
import 'package:boarding_house_finder/features/listings/views/explore_screen.dart';
import 'package:boarding_house_finder/features/map/views/map_home_screen.dart';
import 'package:boarding_house_finder/features/profile/views/profile_screen.dart';
import 'package:boarding_house_finder/shared/widgets/stay_finder_logo.dart';

/// Main 5-destination navigation shell (Home, Explore, Favorites, AI Assistant, Profile).
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;
  String? _lastLoadedUid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ListingsViewModel>().loadInitialPhilippinesHub();
      final uid = context.read<AuthViewModel>().currentUid;
      _lastLoadedUid = uid;
      context.read<FavoritesViewModel>().load(uid: uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (auth.currentUid != _lastLoadedUid) {
      _lastLoadedUid = auth.currentUid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<FavoritesViewModel>().load(uid: auth.currentUid);
        }
      });
    }

    final isWide =
        MediaQuery.sizeOf(context).width >= AppSpacing.desktopBreakpoint;

    final screens = <Widget>[
      const MapHomeScreen(),
      const ExploreScreen(),
      FavoritesScreen(
        onExploreTap: () => setState(() => _selectedIndex = 1),
      ),
      const AssistantScreen(),
      const ProfileScreen(),
    ];

    const destinations = <NavigationDestination>[
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore_rounded),
        label: 'Explore',
      ),
      NavigationDestination(
        icon: Icon(Icons.favorite_border_rounded),
        selectedIcon: Icon(Icons.favorite_rounded),
        label: 'Favorites',
      ),
      NavigationDestination(
        icon: Icon(Icons.auto_awesome_outlined),
        selectedIcon: Icon(Icons.auto_awesome_rounded),
        label: 'AI Assistant',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profile',
      ),
    ];

    if (isWide) {
      return Scaffold(
        appBar: AppBar(
          title: const StayFinderLogo(size: 32),
          actions: [
            IconButton(
              tooltip: 'Favorites',
              onPressed: () => setState(() => _selectedIndex = 2),
              icon: Icon(
                _selectedIndex == 2
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _selectedIndex == 2
                    ? AppColors.primaryGreen
                    : AppColors.mainText,
              ),
            ),
            IconButton(
              tooltip: 'Profile',
              onPressed: () => setState(() => _selectedIndex = 4),
              icon: Icon(
                _selectedIndex == 4
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
                color: _selectedIndex == 4
                    ? AppColors.primaryGreen
                    : AppColors.mainText,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              backgroundColor: AppColors.surfaceWhite,
              indicatorColor: AppColors.primaryGreenSoft,
              selectedIconTheme: const IconThemeData(
                color: AppColors.primaryGreen,
              ),
              unselectedIconTheme: const IconThemeData(
                color: AppColors.secondaryText,
              ),
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: Text('Explore'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.favorite_border_rounded),
                  selectedIcon: Icon(Icons.favorite_rounded),
                  label: Text('Favorites'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome_rounded),
                  label: Text('AI Assistant'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(index: _selectedIndex, children: screens),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: destinations,
        ),
      ),
    );
  }
}
