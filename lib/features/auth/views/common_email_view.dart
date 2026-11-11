
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../widgets/auth_scaffold.dart';

class CommonEmailView extends StatefulWidget {
  const CommonEmailView({super.key});

  @override
  State<CommonEmailView> createState() => _CommonEmailViewState();
}

class _CommonEmailViewState extends State<CommonEmailView> {
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      actionLabel: 'Continue',
      onAction: () {
        final email = _emailController.text.trim();
        if (email.isNotEmpty && email.contains('@')) {
          context.read<AuthBloc>().add(AuthEmailSubmitted(email));
        }
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text(
            'Enter your email address',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          const Text('Email Address', style: TextStyle(fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 6),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.black38),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AuthScaffold.brandGreen, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}