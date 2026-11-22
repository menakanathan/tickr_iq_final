import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'features/alerts/bloc/alerts_bloc.dart';
import 'features/alerts/models/tax_alert.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/portfolio/bloc/portfolio_bloc.dart';
import 'features/portfolio/bloc/portfolio_event.dart';
import 'features/portfolio/bloc/portfolio_state.dart';
import 'features/portfolio/repositories/firestore_portfolio_repository.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'features/tax_preview/bloc/tax_preview_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Register FCM background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
  runApp(TickrIQApp(userId: currentUserId));
}

class TickrIQApp extends StatefulWidget {
  final String userId;

  const TickrIQApp({super.key, required this.userId});

  @override
  State<TickrIQApp> createState() => _TickrIQAppState();
}

class _TickrIQAppState extends State<TickrIQApp> {
  late final AuthBloc _authBloc;
  late final AlertsBloc _alertsBloc;
  late final PortfolioBloc _portfolioBloc;
  late final PortfolioRepository _portfolioRepository;
  late final GoRouter _router;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<PortfolioState>? _portfolioSub;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc();
    _alertsBloc = AlertsBloc()..add(LoadAlerts());
    _portfolioRepository = FirestorePortfolioRepository();
    _portfolioBloc = PortfolioBloc(
      repository: _portfolioRepository,
      userId: widget.userId,
    );
    _portfolioSub = _portfolioBloc.stream.listen((portfolioState) {
      if (portfolioState is PortfolioLoaded) {
        _alertsBloc.add(SyncAlertsWithHoldings(portfolioState.holdings));
      }
    });
    _router = AppRouter.createRouter(_authBloc);

    // Re-bind PortfolioBloc to the active user's Firestore path on login/logout
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      _portfolioBloc.add(SwitchPortfolioUser(user?.uid ?? ''));
    });

    // Initialize FCM & wire directly into AlertsBloc and GoRouter
    NotificationService().initialize(
      onMessageReceived: (RemoteMessage message) {
        final newAlert = TaxAlert(
          id: message.messageId ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          title: message.notification?.title ??
              message.data['title'] ??
              'TAX ALERT',
          date: 'Just now',
          description: message.notification?.body ??
              message.data['body'] ??
              'New alert received.',
          category: AlertCategory.yearEndDeadline,
          isUnread: true,
        );
        _alertsBloc.add(NewAlertReceived(newAlert));
      },
      onNotificationTapped: (Map<String, dynamic> data) {
        _router.go('/alerts');
      },
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _authBloc.close();
    _alertsBloc.close();
    _portfolioBloc.close();
    _portfolioSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PortfolioRepository>.value(
      value: _portfolioRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(
            value: _authBloc,
          ),
          BlocProvider<AlertsBloc>.value(
            value: _alertsBloc,
          ),
          BlocProvider<PortfolioBloc>.value(
            value: _portfolioBloc,
          ),
          BlocProvider<SettingsBloc>(
            create: (context) => SettingsBloc(),
          ),
          BlocProvider<TaxPreviewBloc>(
            create: (context) => TaxPreviewBloc(
              settingsBloc: context.read<SettingsBloc>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
        ),
      ),
    );
  }
}