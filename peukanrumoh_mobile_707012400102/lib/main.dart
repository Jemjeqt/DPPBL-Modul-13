import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/product_cubit.dart';
import 'cubits/product_state.dart';
import 'cubits/connectivity_cubit.dart';
import 'cubits/review_cubit.dart';
import 'cubits/review_state.dart';
import 'cubits/theme_cubit.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';
import 'services/local_db.dart';
import 'utils/helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = LocalDb.instance;
  final theme = await ThemeCubit.loadSavedTheme(db);
  runApp(
    MyApp(
      api: ApiService(db: db),
      initialTheme: theme,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ApiService api;
  final ThemeMode initialTheme;

  const MyApp({super.key, required this.api, required this.initialTheme});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(api.db, initialTheme)),
        BlocProvider(create: (_) => ConnectivityCubit()..startMonitoring()),
        BlocProvider(create: (_) => AuthCubit(api)..checkLogin()),
        BlocProvider(create: (_) => ProductCubit(api)..loadProducts()),
        BlocProvider(create: (_) => ReviewCubit(api)),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ProductCubit, ProductState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ReviewCubit, ReviewState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ConnectivityCubit, bool>(
            listenWhen: (previous, current) => previous != current,
            listener: (context, isOnline) async {
              if (!isOnline) {
                showMessage(
                  'Anda sedang offline, menampilkan data tersimpan',
                  isError: true,
                );
                return;
              }
              final auth = context.read<AuthCubit>();
              final products = context.read<ProductCubit>();
              final reviews = context.read<ReviewCubit>();
              await auth.checkLogin();
              await products.loadProducts(notify: true);
              await reviews.loadReviews();
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp(
            title: 'Peukan Rumoh',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: messengerKey,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            home: const HomePage(),
          ),
        ),
      ),
    );
  }
}
