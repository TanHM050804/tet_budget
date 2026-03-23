import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/implementations/local/app_database.dart';
import 'data/implementations/api/auth_api_impl.dart';
import 'data/implementations/api/category_api_impl.dart';
import 'data/implementations/api/category_type_api_impl.dart';
import 'data/implementations/api/shopping_item_api_impl.dart';
import 'data/implementations/api/price_check_api_impl.dart';
import 'data/implementations/api/purchase_api_impl.dart';
import 'data/implementations/api/receipt_api_impl.dart';
import 'data/implementations/mapper/auth_mapper_impl.dart';
import 'data/implementations/mapper/category_mapper_impl.dart';
import 'data/implementations/mapper/shopping_item_mapper_impl.dart';
import 'data/implementations/repositories/auth_repository_impl.dart';
import 'data/implementations/repositories/category_repository_impl.dart';
import 'data/implementations/repositories/category_type_repository_impl.dart';
import 'data/implementations/repositories/shopping_item_repository_impl.dart';
import 'data/implementations/repositories/price_check_repository_impl.dart';
import 'data/implementations/repositories/purchase_repository_impl.dart';
import 'data/interfaces/repositories/auth_repository.dart';
import 'data/interfaces/repositories/category_repository.dart';
import 'data/interfaces/repositories/category_type_repository.dart';
import 'data/interfaces/repositories/shopping_item_repository.dart';
import 'data/interfaces/repositories/price_check_repository.dart';
import 'data/interfaces/repositories/purchase_repository.dart';
import 'viewmodels/login/login_viewmodel.dart';
import 'viewmodels/login/register_viewmodel.dart';
import 'viewmodels/home/home_viewmodel.dart';
import 'views/login_page.dart';
import 'views/home/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbHelper = AppDatabase.instance;
  await dbHelper.database; // Initialize DB

  final authApi = AuthApiImpl(dbHelper: dbHelper);
  final authMapper = AuthMapperImpl();

  final categoryApi = CategoryApiImpl(dbHelper: dbHelper);
  final categoryMapper = CategoryMapperImpl();

  final categoryTypeApi = CategoryTypeApiImpl(dbHelper: dbHelper);

  final shoppingItemApi = ShoppingItemApiImpl(dbHelper: dbHelper);
  final shoppingItemMapper = ShoppingItemMapperImpl();

  final priceCheckApi = PriceCheckApiImpl(dbHelper: dbHelper);

  final purchaseApi = PurchaseApiImpl(dbHelper: dbHelper);
  final receiptApi = ReceiptApiImpl(dbHelper: dbHelper);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) => AuthRepositoryImpl(authApi, authMapper),
        ),
        Provider<CategoryRepository>(
          create: (_) => CategoryRepositoryImpl(categoryApi, categoryMapper),
        ),
        Provider<CategoryTypeRepository>(
          create: (_) => CategoryTypeRepositoryImpl(categoryTypeApi),
        ),
        Provider<ShoppingItemRepository>(
          create: (_) => ShoppingItemRepositoryImpl(shoppingItemApi, shoppingItemMapper),
        ),
        Provider<PriceCheckRepository>(
          create: (_) => PriceCheckRepositoryImpl(priceCheckApi),
        ),
        Provider<PurchaseRepository>(
          create: (_) => PurchaseRepositoryImpl(purchaseApi, receiptApi),
        ),
        ChangeNotifierProvider<LoginViewModel>(
          create: (context) => LoginViewModel(context.read<AuthRepository>()),
        ),
        ChangeNotifierProvider<RegisterViewModel>(
          create: (context) => RegisterViewModel(context.read<AuthRepository>()),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(
            context.read<AuthRepository>(),
            context.read<CategoryRepository>(),
            context.read<CategoryTypeRepository>(),
            context.read<PurchaseRepository>(),
            context.read<ShoppingItemRepository>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tet Budget',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF5232)),
      ),
      home: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final isLoggedIn = await context.read<AuthRepository>().isLoggedIn();
    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
