import 'dart:async';

import '../../../core/exceptions/api_exception.dart';
import '../../transport/repository/api_transport_repository.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bookings/repository/bookings_repository.dart';
import '../../bookings/screens/my_bookings_screen.dart';
import '../../bookings/view_model/bookings_view_model.dart';
import '../../clinics/repository/clinics_repository.dart';
import '../../clinics/screens/clinics_screen.dart';
import '../../clinics/view_model/clinics_view_model.dart';
import '../../pets/repository/pets_repository.dart';
import '../../pets/screens/pets_screen.dart';
import '../../pets/view_model/pets_view_model.dart';
import '../../profile/screens/profile_screen.dart';
import '../../transport/repository/transport_repository.dart';
import '../../transport/screens/transport_screen.dart';
import '../../transport/view_model/transport_view_model.dart';
import '../../../shared/widgets/responsive.dart';
import '../view_model/home_view_model.dart';
import 'dashboard_tab.dart';

enum HomeTab { home, pets, clinics, bookings, transport, profile }

/// Main shell. Bottom navigation on phones, NavigationRail at >= 600px.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeTab _tab = HomeTab.home;

  Timer? _timer;
  Set<int>? _accepted;
  bool _polling = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll(BuildContext shell) async {
    if (_polling || !shell.mounted) return;
    _polling = true;
    final repo = shell.read<TransportRepository>();
    try {
      final page = await repo.fetchRequests(1);
      if (!shell.mounted) return;
      final accepted = {
        for (final trip in page.results)
          if (trip.driver?['license_plate'] != null) trip.id,
      };
      if (_accepted != null && accepted.difference(_accepted!).isNotEmpty) {
        ScaffoldMessenger.of(shell).showSnackBar(
          const SnackBar(content: Text('Заявка на перевозку принята')),
        );
      }
      (_accepted ??= <int>{}).addAll(accepted);
      if (_tab == HomeTab.transport) {
        shell.read<TransportViewModel>().applyUpdates(page.results);
      }
    } on ApiException {
      // A temporary network failure should not clear the last known trips.
    } finally {
      _polling = false;
    }
  }

  static const _destinations = [
    (HomeTab.home, Icons.home_outlined, Icons.home, 'Home'),
    (HomeTab.pets, Icons.pets_outlined, Icons.pets, 'Pets'),
    (
      HomeTab.clinics,
      Icons.local_hospital_outlined,
      Icons.local_hospital,
      'Clinics',
    ),
    (HomeTab.bookings, Icons.event_note_outlined, Icons.event_note, 'Bookings'),
    (
      HomeTab.transport,
      Icons.local_shipping_outlined,
      Icons.local_shipping,
      'Transport',
    ),
    (HomeTab.profile, Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    // Feature view models live as long as the signed-in session.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (c) => HomeViewModel(
            c.read<PetsRepository>(),
            c.read<BookingsRepository>(),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (c) => PetsViewModel(c.read<PetsRepository>())..load(),
        ),
        ChangeNotifierProvider(
          create: (c) => ClinicsViewModel(c.read<ClinicsRepository>())..load(),
        ),
        ChangeNotifierProvider(
          create: (c) =>
              BookingsViewModel(c.read<BookingsRepository>())..load(),
        ),
        ChangeNotifierProvider(
          create: (c) => TransportViewModel(c.read<TransportRepository>()),
        ),
      ],
      child: Builder(builder: _buildShell),
    );
  }

  void _select(BuildContext context, HomeTab tab) {
    // Bookings may have been created from clinic screens: refresh quietly.
    if (tab == HomeTab.bookings) {
      context.read<BookingsViewModel>().load(silent: true);
    }
    if (tab == HomeTab.transport) context.read<TransportViewModel>().load();
    if (tab == HomeTab.home) context.read<HomeViewModel>().load();
    setState(() => _tab = tab);
  }

  Widget _buildShell(BuildContext context) {
    if (_timer == null &&
        context.read<TransportRepository>() is ApiTransportRepository) {
      _timer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _poll(context),
      );
      _poll(context);
    }
    final pages = [
      DashboardTab(onOpenTab: (tab) => _select(context, tab)),
      const PetsScreen(),
      const ClinicsScreen(),
      MyBookingsScreen(
        onFindClinic: () => _select(context, HomeTab.clinics),
        onOpenTransport: () => _select(context, HomeTab.transport),
      ),
      if (_tab == HomeTab.transport)
        TransportScreen(
          onOpenBookings: () => _select(context, HomeTab.bookings),
        )
      else
        const SizedBox.shrink(),
      const ProfileScreen(),
    ];
    final body = IndexedStack(index: _tab.index, children: pages);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= kWideBreakpoint) {
          return Scaffold(
            key: const Key('home_wide'),
            body: Row(
              children: [
                SafeArea(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: NavigationRail(
                      selectedIndex: _tab.index,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (i) =>
                          _select(context, HomeTab.values[i]),
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.$2),
                            selectedIcon: Icon(d.$3),
                            label: Text(d.$4),
                          ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          key: const Key('home_narrow'),
          body: body,
          bottomNavigationBar: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: NavigationBar(
              selectedIndex: _tab.index,
              onDestinationSelected: (i) => _select(context, HomeTab.values[i]),
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.$2),
                    selectedIcon: Icon(d.$3),
                    label: d.$4,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
