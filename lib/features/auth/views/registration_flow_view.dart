import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class RegistrationFlowView extends StatefulWidget {
  const RegistrationFlowView({super.key});

  @override
  State<RegistrationFlowView> createState() => _RegistrationFlowViewState();
}

class _RegistrationFlowViewState extends State<RegistrationFlowView> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 1: return 'What is your full name?';
      case 2: return 'Enter your email address';
      case 3: return 'Verify your email address';
      case 4: return 'When were you born?';
      case 5: return 'Choose your username';
      case 6: return 'Set your password';
      default: return 'All done!';
    }
  }

  String _getStepHint(int step) {
    switch (step) {
      case 1: return 'First and last name';
      case 2: return 'name@example.com';
      case 3: return 'Enter 6-digit code';
      case 4: return 'MM/DD/YYYY';
      case 5: return 'Username';
      case 6: return 'At least 8 characters';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go('/portfolio');
        }
      },
      builder: (context, state) {
        final step = state.onboardingStep;

        return Scaffold(
          appBar: AppBar(
            title: Text('Step $step of 6'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  context.pop();
                } else {
                  context.go('/auth/login');
                }
              },
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(value: step / 6),
                const SizedBox(height: 32),
                Text(
                  _getStepTitle(step),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                if (step == 3) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'We sent a 6-digit verification code to your email.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
                const SizedBox(height: 24),
                TextField(
                  controller: _inputController,
                  obscureText: step == 6,
                  decoration: InputDecoration(
                    hintText: _getStepHint(step),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    context.read<AuthBloc>().add(
                      SubmitRegistrationStep({'step': step, 'val': _inputController.text}),
                    );
                    _inputController.clear();
                  },
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text(step == 6 ? 'Complete & Launch' : 'Continue'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}