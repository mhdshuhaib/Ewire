import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';

/// A wrapper widget that listens to global authentication changes.
/// If the user's session is invalidated (e.g. deleted or disabled),
/// this automatically clears the navigation stack and routes to the Login screen.
class GlobalAuthListener extends StatefulWidget {
  final Widget child;

  const GlobalAuthListener({super.key, required this.child});

  @override
  State<GlobalAuthListener> createState() => _GlobalAuthListenerState();
}

class _GlobalAuthListenerState extends State<GlobalAuthListener> {
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = FirebaseAuth.instance.userChanges().listen((user) {
      if (user == null) {
        Future.microtask(() {
          final navigator = AppRoutes.navigatorKey.currentState;
          if (navigator != null) {
            // Ensure we don't spam navigations if already on auth routes
            bool isAuthRoute = false;
            navigator.popUntil((route) {
              if (route.settings.name == AppRoutes.login ||
                  route.settings.name == AppRoutes.signUp ||
                  route.settings.name == AppRoutes.splash) {
                isAuthRoute = true;
              }
              return true; // Don't actually pop anything here
            });

            if (!isAuthRoute) {
              navigator.pushNamedAndRemoveUntil(AppRoutes.login, (r) => false);
            }
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
