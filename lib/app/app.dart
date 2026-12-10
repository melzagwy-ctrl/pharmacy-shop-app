import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/connectivity/connectivity_cubit.dart';
import '../core/connectivity/offline_banner.dart';
import '../core/di/injection.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/cubit/auth_state.dart';
import 'app_config.dart';
import 'app_router.dart';
import 'auth_gate.dart';
import 'theme.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class PharmacyApp extends StatelessWidget {
  const PharmacyApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>(
          create: (_) => getIt<AuthCubit>()..watchAuthState(),
        ),
        BlocProvider<ConnectivityCubit>(
          create: (_) => getIt<ConnectivityCubit>()..start(),
        ),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (AuthState previous, AuthState current) =>
            current is AuthSignedOut && previous is! AuthSignedOut,
        listener: (BuildContext context, AuthState state) => appNavigatorKey
            .currentState
            ?.popUntil((Route<dynamic> route) => route.isFirst),
        child: MaterialApp(
          navigatorKey: appNavigatorKey,
          title: config.appName,
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: OfflineBanner(child: AuthGate(config: config)),
          routes: buildRoutes(),
        ),
      ),
    );
  }
}
