import 'package:flutter/material.dart';

class AuthScaffold extends StatelessWidget {
  final Widget body;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool showBack;
  final VoidCallback? onBack;
  final bool isLoading;

  const AuthScaffold({
    super.key,
    required this.body,
    required this.actionLabel,
    this.onAction,
    this.showBack = true,
    this.onBack,
    this.isLoading = false,
  });

  static const Color brandGreen = Color(0xFF14532D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              )
            : const SizedBox.shrink(),
        title: const Text(
          'TickrIQ',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: body),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandGreen,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          actionLabel,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}