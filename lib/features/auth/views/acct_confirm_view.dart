import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/auth_scaffold.dart';

class AcctConfirmView extends StatelessWidget {
  const AcctConfirmView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: false,
      actionLabel: 'Proceed to Login',
      onAction: () {
        context.go('/login');
      },
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 32),
          Text(
            'All done!',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Login with your username and password.',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}