import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../widgets/auth_scaffold.dart';

class CommonVerifyView extends StatefulWidget {
  const CommonVerifyView({super.key});

  @override
  State<CommonVerifyView> createState() => _CommonVerifyViewState();
}

class _CommonVerifyViewState extends State<CommonVerifyView> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submitCode() {
    final code = _codeController.text.trim();
    if (code.length == 6) {
      context.read<AuthBloc>().add(AuthVerifyCodeSubmitted(code));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the complete 6-digit code.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select((AuthBloc b) => b.state.email) ?? 'your email';

    return AuthScaffold(
      actionLabel: 'Continue',
      onAction: _submitCode, // Triggered when tapping the bottom "Continue" button
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text(
            'Verify your email address',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'We sent a 6-digit code to $email',
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          const Text(
            'Enter Code',
            style: TextStyle(fontSize: 13, color: Colors.black87),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            autofocus: true,
            onSubmitted: (_) => _submitCode(), // Triggered when tapping "Done" on the keyboard
            decoration: InputDecoration(
              hintText: 'e.g. 123456',
              counterText: '',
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
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                "Didn't receive a code? ",
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              GestureDetector(
                onTap: () {
                  context.read<AuthBloc>().add(AuthResendCodeRequested());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('A new 6-digit code has been generated. Check your console.'),
                      backgroundColor: AuthScaffold.brandGreen,
                    ),
                  );
                },
                child: const Text(
                  'Resend code',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AuthScaffold.brandGreen,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}