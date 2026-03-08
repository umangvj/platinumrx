import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:platinumrx/features/home/presentation/screens/main_screen.dart';
import 'package:platinumrx/features/products/presentation/bloc/product_bloc.dart';
import 'package:platinumrx/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const PlatinumRxApp());
}

class PlatinumRxApp extends StatelessWidget {
  const PlatinumRxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductBloc>(
          create: (_) =>
              di.sl<ProductBloc>()..add(const ProductLoadRequested()),
        ),
        BlocProvider<CartBloc>(
          create: (_) => di.sl<CartBloc>()..add(const CartLoadRequested()),
        ),
      ],
      child: MaterialApp(
        title: 'PlatinumRx',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MainScreen(),
      ),
    );
  }
}
