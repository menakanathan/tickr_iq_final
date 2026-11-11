import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../widgets/auth_scaffold.dart';

class AcctRecoveryView extends StatefulWidget {
  const AcctRecoveryView({super.key});

  @override
  State<AcctRecoveryView> createState() => _AcctRecoveryViewState();
}

class _AcctRecoveryViewState extends State<AcctRecoveryView> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final username = context.select((AuthBloc b) => b.state.username) ?? 'User';

    return AuthScaffold(
      actionLabel: 'Continue',
      onAction: () {
        if (_newPasswordController.text == _confirmPasswordController.text) {
          context.read<AuthBloc>().add(AuthPasswordResetSubmitted(_newPasswordController.text));
        }
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const Text('Your username is', style: TextStyle(fontSize: 14, color: Colors.black87)),
          const SizedBox(height: 4),
          Text(username, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text('Enter New Password', style: TextStyle(fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 6),
          TextField(
            controller: _newPasswordController,
            obscureText: true,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
          ),
          const SizedBox(height: 18),
          const Text('Confirm New Password', style: TextStyle(fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 6),
          TextField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
          ),
        ],
      ),
    );
  }
}