// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

// error_app.dart
import 'package:flutter/material.dart';

class ErrorApp extends StatelessWidget {
  final Object error; // Can be String, Exception, or any error object
  final StackTrace?
      stackTrace; // Optional: for more detailed logging or display

  const ErrorApp({
    super.key,
    required this.error,
    this.stackTrace,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Error',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      // _ErrorView is built below MaterialApp, so Theme.of(context) inside it
      // resolves to this app's theme (including dark mode) instead of the
      // fallback theme.
      home: _ErrorView(error: error, stackTrace: stackTrace),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _ErrorView extends StatelessWidget {
  final Object error;
  final StackTrace? stackTrace;

  const _ErrorView({
    required this.error,
    this.stackTrace,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buffer = StringBuffer(
        'An unexpected error occurred during application startup.\n\n$error');
    if (stackTrace != null) {
      buffer.write('\n\n$stackTrace');
    }
    final String errorMessage = buffer.toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Initialization Error'),
        backgroundColor: Colors.red[700],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.error_outline,
                color: Colors.red[700],
                size: 60,
              ),
              const SizedBox(height: 20),
              Text(
                'Oops! Something went wrong.',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                'The application could not start correctly. Please see the details below:',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8.0),
                    border:
                        Border.all(color: theme.colorScheme.outlineVariant)),
                child: SingleChildScrollView(
                  // In case error message is long
                  child: Text(
                    errorMessage,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Please try restarting the application. If the problem persists, contact support.',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
