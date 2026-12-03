import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/restaurant_provider.dart';
import '../providers/theme_provider.dart';
import 'dishes_screen.dart';
import 'orders_screen.dart';
import 'tables_screen.dart';
import 'users_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final token = context.read<AuthProvider>().token!;
      context.read<RestaurantProvider>().loadAll(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final cartCount = context.watch<RestaurantProvider>().cartItems.length;

    final pages = <Widget>[
      const TablesScreen(),
      const DishesScreen(),
      const OrdersScreen(),
      if (isAdmin) const UsersScreen(),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.table_restaurant_outlined),
        selectedIcon: Icon(Icons.table_restaurant),
        label: 'Salón',
      ),
      const NavigationDestination(
        icon: Icon(Icons.lunch_dining_outlined),
        selectedIcon: Icon(Icons.lunch_dining),
        label: 'Menú',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: cartCount > 0,
          label: Text('$cartCount'),
          child: const Icon(Icons.receipt_long_outlined),
        ),
        selectedIcon: Badge(
          isLabelVisible: cartCount > 0,
          label: Text('$cartCount'),
          child: const Icon(Icons.receipt_long),
        ),
        label: 'Comandas',
      ),
      if (isAdmin)
        const NavigationDestination(
          icon: Icon(Icons.manage_accounts_outlined),
          selectedIcon: Icon(Icons.manage_accounts),
          label: 'Equipo',
        ),
    ];

    final safeIndex = _index >= pages.length ? 0 : _index;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                width: 30,
                height: 30,
                child: Transform.scale(
                  scale: 1.5,
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    fit: BoxFit.cover,
                    cacheWidth: 160,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('BistroPOS'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_outlined,
            ),
            tooltip: themeProvider.isDark ? 'Modo Claro' : 'Modo Oscuro',
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'Sincronizar',
            onPressed: () {
              final token = context.read<AuthProvider>().token!;
              context.read<RestaurantProvider>().loadAll(token);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Cerrar sesión',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: pages[safeIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: destinations,
      ),
    );
  }
}