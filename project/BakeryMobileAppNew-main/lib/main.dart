import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Импорт сервисов и моделей
import '/services/api_service.dart';
import '/models/cake_model.dart';
import '/models/payment_card.dart';
import 'providers/auth_provider.dart';

// Импорт экранов
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/qrcode_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/admin/presentation/screens/admin_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/presentation/screens/payment_screen.dart';
import 'features/profile/presentation/screens/card_payment_screen.dart';
import 'screens/cart_screen.dart';
import 'features/box-design/presentation/screens/boxdesign_screen.dart';
import 'features/cake-constructor/presentation/screens/layer_selection.dart';
import 'screens/catalog_screen.dart';
import 'widgets/custom_bottom_nav.dart';
import 'bloc/catalog_bloc.dart';

void main() {
  final httpClient = http.Client();
  final apiService = ApiService(client: httpClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CakeModel()),
        BlocProvider(
          create: (context) => CatalogBloc(apiService: apiService)..add(LoadProducts()),
        ),
      ],
      child: MyApp(apiService: apiService),
    ),
  );
}

class MyApp extends StatelessWidget {
  final ApiService apiService;

  const MyApp({super.key, required this.apiService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crumbl App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: const Color(0xFFF85A9C),
        useMaterial3: true,
        textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'Poppins')),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/main': (context) => const MainAppScreen(),
        '/cart': (context) {
          final token = context.watch<AuthProvider>().token;
          return CartScreen(token: token);
        },
        '/admin': (context) => const AdminPanelScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/payment': (context) => const PaymentScreen(),
        '/catalog': (context) => const CatalogScreen(),
        '/boxdesign': (context) => const BoxDesignScreen(),
        '/qrcode': (context) => const QRCodeScreen(),
        '/card_payment': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as PaymentCard?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Error: Card data not provided')),
            );
          }
          return CardPaymentScreen(card: args);
        },
        '/layer': (context) {
          final cakeModel = context.read<CakeModel>();
          return LayerSelectionScreen(
            cakeModel: cakeModel,
            apiService: apiService,
          );
        },
      },
    );
  }
}

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _selectedIndex = 0;

  void _onTabChange(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const HomeScreen(),
      const CatalogScreen(),
      CartScreen(token: context.watch<AuthProvider>().token),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onTabChange: _onTabChange,
      ),
    );
  }
}
