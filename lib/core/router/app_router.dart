// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/views/alerts_view.dart';
import '../../features/portfolio/models/holding.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/bloc/auth_state.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/registration_flow_view.dart';
import '../../features/portfolio/models/position.dart';
import '../../features/portfolio/views/portfolio_view.dart';
import '../../features/portfolio/views/ticker_detail_view.dart';
import '../../features/search/views/stock_search_view.dart';
import '../../features/settings/views/settings_tax_profile_view.dart';
import '../../features/tax_preview/views/sell_tax_preview_view.dart';
import '../../features/scanner/views/smart_scanner_view.dart';
import '../../features/splash/views/animated_splash_view.dart';
import 'main_scaffold_shell.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/portfolio',
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) {
        final authStatus = authBloc.state.status;
        final isAuthRoute = state.matchedLocation.startsWith('/auth');

        // Unauthenticated users must stay in /auth
        if (authStatus != AuthStatus.authenticated && !isAuthRoute) {
          return '/auth/login';
        }
        // Authenticated users shouldn't be in /auth
        if (authStatus == AuthStatus.authenticated && isAuthRoute) {
          return '/portfolio';
        }
        return null;
      },
      routes: [
        // Auth Sub-routes
        GoRoute(
          path: '/',
          builder: (context, state) => const AnimatedSplashView(),
        ),
        GoRoute(
          path: '/auth/login',
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(
          path: '/auth/register',
          builder: (context, state) => const RegistrationFlowView(),
        ),
        // lib/core/router/app_router.dart
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: '/scanner',
          builder: (context, state) => const SmartScannerView(),
        ),
        // Stateful Navigation Shell (Branches 0, 1, 2, 3)
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainScaffoldShell(navigationShell: navigationShell);
          },
          branches: [
            // Branch 0: Portfolio & Holdings
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/portfolio',
                  builder: (context, state) => const PortfolioView(),
                  routes: [
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      path: 'ticker/:symbol',
                      builder: (context, state) {
                        Position? position;

                          if (state.extra is Position) {
                                position = state.extra as Position;
                              } else if (state.extra is Holding) {
                                final h = state.extra as Holding;
                                final symbol = state.pathParameters['symbol'] ?? h.ticker;

                                position = Position(
                                  ticker: symbol,
                                  companyName: symbol, // Fallback since Holding does not store companyName
                                  shares: h.shares,
                                  currentPrice: h.currentPrice,
                                  dailyChangePercent: 0.0,
                                  totalReturn: h.totalReturn,
                                  acquisitionDate: h.purchaseDate,
                                );
                        }
                        return TickerDetailView(position: position);
                      },
                      routes: [
                        GoRoute(
                          parentNavigatorKey: rootNavigatorKey,
                          path: 'tax-preview',
                          builder: (context, state) {
                            final position = state.extra as Position?;
                            return SellTaxPreviewView(position: position);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // Branch 1: Search Stocks & ETFs
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/search',
                  builder: (context, state) => const StockSearchView(),
                ),
              ],
            ),

            // Branch 2: Alerts
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/alerts',
                  builder: (context, state) => const AlertsView(),
                ),
              ],
            ),

            // Branch 3: Settings & Tax Profile
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => const SettingsTaxProfileView(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}