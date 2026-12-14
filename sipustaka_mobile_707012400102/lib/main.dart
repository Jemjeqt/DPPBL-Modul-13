import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/book_cubit.dart';
import 'cubits/book_state.dart';
import 'cubits/connectivity_cubit.dart';
import 'cubits/loan_cubit.dart';
import 'cubits/loan_state.dart';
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
        BlocProvider(create: (_) => BookCubit(api)..loadBooks()),
        BlocProvider(create: (_) => LoanCubit(api)),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) =>
                previous.isLoggedIn != current.isLoggedIn,
            listener: (context, state) {
              final loanCubit = context.read<LoanCubit>();
              state.isLoggedIn ? loanCubit.loadLoans() : loanCubit.reset();
            },
          ),
          BlocListener<BookCubit, BookState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<LoanCubit, LoanState>(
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
              final books = context.read<BookCubit>();
              final loans = context.read<LoanCubit>();
              await auth.checkLogin();
              await books.loadBooks(notify: true);
              if (auth.state.isLoggedIn) await loans.loadLoans();
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp(
            title: 'SiPustaka',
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
