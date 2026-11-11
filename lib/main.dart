import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'features/alerts/bloc/alerts_bloc.dart';
import 'features/alerts/models/tax_alert.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/portfolio/bloc/portfolio_bloc.dart';
import 'features/portfolio/data/portfolio_seeder.dart';
import 'features/portfolio/repositories/firestore_portfolio_repository.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'features/tax_preview/bloc/tax_preview_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Register FCM background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  const currentUserId = 'demo_user';

  // Seed portfolio with test data
  await PortfolioSeeder.seedUserPortfolio(
    userId: currentUserId,
    overwriteExisting: true,
  );

  runApp(const TickrIQApp(userId: currentUserId));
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
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc();
    _alertsBloc = AlertsBloc()..add(LoadAlerts());
    // Initialize the router using AppRouter's factory method
    _router = AppRouter.createRouter(_authBloc);

    // Initialize FCM & wire directly into AlertsBloc and GoRouter
    NotificationService().initialize(
      onMessageReceived: (RemoteMessage message) {
        final newAlert = TaxAlert(
          id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
          title: message.notification?.title ?? message.data['title'] ?? 'TAX ALERT',
          date: 'Just now',
          description: message.notification?.body ?? message.data['body'] ?? 'New alert received.',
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
    _authBloc.close();
    _alertsBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PortfolioRepository>(
          create: (context) => FirestorePortfolioRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(
            value: _authBloc,
          ),
          BlocProvider<AlertsBloc>.value(
            value: _alertsBloc,
          ),
          BlocProvider<PortfolioBloc>(
            create: (context) => PortfolioBloc(
              repository: context.read<PortfolioRepository>(),
              userId: widget.userId,
            ),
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