import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import 'common_dob_view.dart';
import 'common_email_view.dart';
import 'common_verify_view.dart';
import 'new_acct_setup_view.dart';
import 'acct_recovery_view.dart';
import 'acct_confirm_view.dart';

class RegistrationFlowView extends StatelessWidget {
  const RegistrationFlowView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        switch (state.step) {
          case AuthStep.dob:
            return const CommonDobView();
          case AuthStep.email:
            return const CommonEmailView();
          case AuthStep.verify:
            return const CommonVerifyView();
          case AuthStep.accountSetup:
            return const NewAcctSetupView();
          case AuthStep.recovery:
            return const AcctRecoveryView();
          case AuthStep.confirmed:
            return const AcctConfirmView();
        }
      },
    );
  }
}