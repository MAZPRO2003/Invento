import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invento/core/theme/app_theme.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/inventory/domain/product.dart';
import 'package:invento/features/transactions/domain/transaction.dart';
import 'package:invento/features/dashboard/presentation/dashboard_screen.dart';
import 'package:invento/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:invento/features/inventory/presentation/screens/add_edit_product_screen.dart';
import 'package:invento/features/inventory/presentation/screens/scanner_screen.dart';
import 'package:invento/features/inventory/presentation/screens/rfid_scanner_screen.dart';
import 'package:invento/features/inventory/presentation/screens/ar_stock_search_screen.dart';
import 'package:invento/features/inventory/presentation/screens/stock_take_screen.dart';
import 'package:invento/features/inventory/presentation/screens/low_stock_screen.dart';
import 'package:invento/features/transactions/presentation/screens/transaction_history_screen.dart';
import 'package:invento/features/auth/presentation/providers/auth_provider.dart';
import 'package:invento/features/inventory/domain/warehouse.dart';
import 'package:invento/features/inventory/domain/category.dart';
import 'package:invento/features/financials/domain/expense.dart';
import 'package:invento/features/financials/domain/order.dart';
import 'package:invento/features/financials/presentation/screens/expenses_screen.dart';
import 'package:invento/features/financials/presentation/screens/orders_screen.dart';
import 'package:invento/core/routing/scaffold_with_nav_bar.dart';
import 'package:invento/features/dashboard/presentation/reports_screen.dart';
import 'package:invento/features/auth/presentation/screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    debugPrint('Starting Hive initialization...');
    await Hive.initFlutter();
    
    // Register Adapters
    debugPrint('Registering Hive adapters...');
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(InventoryTransactionAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(WarehouseAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(ExpenseAdapter());
    Hive.registerAdapter(OrderAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(OrderTypeAdapter());
    Hive.registerAdapter(OrderStatusAdapter());
    
    // Open Boxes
    debugPrint('Opening Hive boxes...');
    await Hive.openBox<Product>('products');
    await Hive.openBox<InventoryTransaction>('transactions');
    await Hive.openBox<Warehouse>('warehouses');
    await Hive.openBox<Category>('categories');
    await Hive.openBox<Expense>('expenses');
    await Hive.openBox<Order>('orders');
    
    debugPrint('Initialization complete. Running App.');
  } catch (e, stackTrace) {
    debugPrint('FATAL ERROR DURING INITIALIZATION: $e');
    debugPrint(stackTrace.toString());
    // In case of corruption, we could potentially delete boxes, but let's see the error first.
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorDashboardKey = GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final _shellNavigatorInventoryKey = GlobalKey<NavigatorState>(debugLabel: 'inventory');
final _shellNavigatorReportsKey = GlobalKey<NavigatorState>(debugLabel: 'reports');
final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

final _router = GoRouter(
  initialLocation: '/splash',
  navigatorKey: _rootNavigatorKey,
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorDashboardKey,
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: 'scanner',
              builder: (context, state) => const ScannerScreen(),
            ),
            GoRoute(
              path: 'rfid',
              builder: (context, state) => const RfidScannerScreen(),
            ),
            GoRoute(
              path: 'ar',
              builder: (context, state) => const ArStockSearchScreen(),
            ),
            GoRoute(
              path: 'audit',
              builder: (context, state) => const StockTakeScreen(),
            ),
            GoRoute(
              path: 'expenses',
              builder: (context, state) => const ExpensesScreen(),
            ),
            GoRoute(
              path: 'orders',
              builder: (context, state) => const OrdersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorInventoryKey,
          routes: [
            GoRoute(
              path: '/inventory',
              builder: (context, state) => const InventoryScreen(),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) => const AddEditProductScreen(),
                ),
                GoRoute(
                  path: 'edit/:id',
                  builder: (context, state) => AddEditProductScreen(productId: state.pathParameters['id']),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorReportsKey,
          routes: [
            GoRoute(
              path: '/reports',
              builder: (context, state) => const ReportsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorProfileKey,
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/scanner',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ScannerScreen(),
    ),
    GoRoute(
      path: '/history',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TransactionHistoryScreen(),
    ),
    GoRoute(
      path: '/low-stock',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LowStockScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Invento',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) context.go('/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 80, color: Color(0xFF10B981)),
            SizedBox(height: 16),
            Text(
              'INVENTO',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text('Welcome Back', style: AppTextStyles.h1),
              Text('Sign in to manage your inventory', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 48),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(authProvider.notifier).login(
                      _emailController.text,
                      _passwordController.text,
                    );
                    context.go('/');
                  },
                  child: const Text('Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
