import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/stylehub_theme.dart';
import 'features/admin/screens/admin_dashboard_screen.dart';
import 'features/admin/screens/admin_products_screen.dart';
import 'features/admin/screens/users_screen.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/profile_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/catalog/screens/category_screen.dart';
import 'features/catalog/screens/product_detail_screen.dart';
import 'features/catalog/screens/home_screen.dart';
import 'features/cart/screens/cart_screen.dart';
import 'features/orders/screens/order_detail_screen.dart';
import 'features/orders/screens/orders_screen.dart';
import 'features/wishlist/screens/wishlist_screen.dart';
import 'features/admin/screens/product_form_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.initialize();
      if (mounted) {
        setState(() {
          _initialized = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return MaterialApp(
      title: 'StyleHub',
      debugShowCheckedModeBanner: false,
      theme: StyleHubTheme.buildTheme(),
      home: !_initialized
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : authProvider.user == null
          ? const LoginScreen()
          : const HomeScreen(),
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        SignupScreen.routeName: (_) => const SignupScreen(),
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        CategoryScreen.routeName: (context) {
          final category = ModalRoute.of(context)!.settings.arguments;
          return CategoryScreen(category: category as dynamic);
        },
        ProductDetailScreen.routeName: (context) {
          final productId =
              ModalRoute.of(context)!.settings.arguments as String;
          return ProductDetailScreen(productId: productId);
        },
        CartScreen.routeName: (_) => const CartScreen(),
        WishlistScreen.routeName: (_) => const WishlistScreen(),
        OrdersScreen.routeName: (_) => const OrdersScreen(),
        OrderDetailScreen.routeName: (context) {
          final orderId = ModalRoute.of(context)!.settings.arguments as String;
          return OrderDetailScreen(orderId: orderId);
        },
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        AdminDashboardScreen.routeName: (_) => const AdminDashboardScreen(),
        AdminProductsScreen.routeName: (_) => const AdminProductsScreen(),
        ProductFormScreen.routeName: (_) => const ProductFormScreen(),
        UsersScreen.routeName: (_) => const UsersScreen(),
      },
    );
  }
}
