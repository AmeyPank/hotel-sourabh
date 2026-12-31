import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'core/constants.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/account_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dining_screen.dart';
import 'screens/events_screen.dart';
import 'screens/home_screen.dart';
import 'screens/info_screen.dart';
import 'screens/rooms_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/launcher_service.dart';
import 'state/app_state.dart';
import 'widgets/shared_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kReleaseMode) {
    ErrorWidget.builder = (details) => Material(
          color: AppTheme.canvas,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 40,
                    color: AppTheme.gold,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Something went wrong loading this view.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Please restart the app or call ${HotelConstants.primaryPhoneDisplay}.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        );
  }

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (_) {
    // Allow app to keep running if Firebase fails to initialize.
  }

  final state = AppState(
    auth: firebaseReady ? AuthService() : null,
    firestore: firebaseReady ? FirestoreService() : null,
    firebaseEnabled: firebaseReady,
  );
  try {
    await state.init();
  } catch (_) {
    // Proceed with empty state if local storage is unavailable.
  }
  runApp(HotelSourabhApp(state: state));
}

class HotelSourabhApp extends StatelessWidget {
  final AppState state;
  const HotelSourabhApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${HotelConstants.name} — Nanded',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (state.firebaseEnabled && !state.isSignedIn) {
            return AuthScreen(state: state);
          }
          return AppShell(state: state);
        },
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  final AppState state;
  const AppShell({super.key, required this.state});

  static const _destinations = [
    (label: 'Home', icon: Icons.home_outlined, selected: Icons.home_rounded),
    (label: 'Rooms', icon: Icons.bed_outlined, selected: Icons.bed_rounded),
    (
      label: 'Dining',
      icon: Icons.restaurant_outlined,
      selected: Icons.restaurant_rounded
    ),
    (
      label: 'Events',
      icon: Icons.celebration_outlined,
      selected: Icons.celebration_rounded
    ),
    (label: 'Info', icon: Icons.info_outline, selected: Icons.info_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isWide = MediaQuery.sizeOf(context).width >= 760;
        final pages = [
          HomeScreen(state: state),
          RoomsScreen(state: state),
          DiningScreen(state: state),
          EventsScreen(state: state),
          InfoScreen(state: state),
        ];

        final body = IndexedStack(
          index: state.tabIndex,
          children: pages,
        );

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: state.tabIndex,
                  onDestinationSelected: state.setTab,
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: BrandCrest(size: 40),
                  ),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: state.isAdmin
                                  ? 'Account & Admin Panel'
                                  : 'Account & Preferences',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AccountScreen(state: state),
                                ),
                              ),
                              icon: Icon(
                                state.isAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : Icons.person_outline_rounded,
                                color: state.isSignedIn
                                    ? AppTheme.gold
                                    : AppTheme.inkMuted,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Call Front Desk',
                              onPressed: () => LauncherService.call(context),
                              icon: const Icon(Icons.call_rounded,
                                  color: AppTheme.gold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  destinations: _destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selected),
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: SafeArea(child: body)),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: const Row(
              children: [
                BrandCrest(size: 32),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    HotelConstants.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: state.isAdmin
                    ? 'Account & Admin Panel'
                    : 'Account & Preferences',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AccountScreen(state: state),
                  ),
                ),
                icon: Icon(
                  state.isAdmin
                      ? Icons.admin_panel_settings_outlined
                      : Icons.person_outline_rounded,
                  size: 22,
                ),
              ),
              IconButton(
                tooltip: 'Call Hotel Sourabh',
                onPressed: () => LauncherService.call(context),
                icon: const Icon(Icons.call_outlined, size: 21),
              ),
              IconButton(
                tooltip: 'Directions',
                onPressed: () => LauncherService.openMaps(context),
                icon: const Icon(Icons.directions_outlined, size: 22),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: body,
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppTheme.border)),
            ),
            child: NavigationBar(
              selectedIndex: state.tabIndex,
              onDestinationSelected: state.setTab,
              destinations: _destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: d.label == 'Dining' && state.cartItemCount > 0
                          ? Badge.count(
                              count: state.cartItemCount,
                              backgroundColor: AppTheme.gold,
                              child: Icon(d.icon),
                            )
                          : Icon(d.icon),
                      selectedIcon: Icon(d.selected),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
