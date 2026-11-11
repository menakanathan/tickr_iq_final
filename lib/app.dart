// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';

import 'features/settings/bloc/settings_bloc.dart';
import 'features/tax_preview/bloc/tax_preview_bloc.dart';
import 'features/alerts/bloc/alerts_bloc.dart';

// At the top of lib/app.dart, ensure these imports exist:
import 'features/portfolio/bloc/portfolio_bloc.dart';
import 'features/portfolio/bloc/portfolio_event.dart';
import 'features/portfolio/repositories/firestore_portfolio_repository.dart';

class TickrIQAppRoot extends StatefulWidget {
  const TickrIQAppRoot({super.key});

  @override
  State<TickrIQAppRoot> createState() => _TickrIQAppRootState();
}

class _TickrIQAppRootState extends State<TickrIQAppRoot> {
  late final AuthBloc _authBloc;
  late final PortfolioBloc _portfolioBloc;
  late final SettingsBloc _settingsBloc;
  late final TaxPreviewBloc _taxPreviewBloc;
  late final AlertsBloc _alertsBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc();
    //_portfolioBloc = PortfolioBloc();
    _settingsBloc = SettingsBloc();
    // Pass settingsBloc into TaxPreviewBloc
    _taxPreviewBloc = TaxPreviewBloc(settingsBloc: _settingsBloc);
    _alertsBloc = AlertsBloc()..add(LoadAlerts()); // Load alerts on initialization
  }

  @override
  void dispose() {
    _authBloc.close();
    _portfolioBloc.close();
    _settingsBloc.close();
    _taxPreviewBloc.close();
    _alertsBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider<PortfolioBloc>(
          create: (context) => PortfolioBloc(
            repository: FirestorePortfolioRepository(),
            userId: 'demo_user', // or from AuthBloc
          )..add(const PortfolioSubscriptionRequested()),
        ),
       // BlocProvider.value(value: _portfolioBloc),
        BlocProvider.value(value: _settingsBloc),
        BlocProvider.value(value: _taxPreviewBloc),
        BlocProvider.value(value: _alertsBloc),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.createRouter(context.read<AuthBloc>());
          return MaterialApp.router(
            title: 'TickrIQ',
            theme: AppTheme.lightTheme,
            routerConfig: router,
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              return MediaQuery(
                // Clamps text scaler to 1.0, preventing dynamic scaling during scroll/gestures
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                ),
                child: child!,
              );
            },  
          );
        },
      ),
    );
  }
}