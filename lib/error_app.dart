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
    String errorMessage =
        "An unexpected error occurred during application startup.";
    if (error is String) {
      errorMessage = error as String;
    } else if (error is Exception) {
      errorMessage = "Error: ${(error as Exception).toString()}";
    }
    print("====== CRITICAL INITIALIZATION ERROR ======");
    print("Error: $error");
    if (stackTrace != null) {
      print("StackTrace: \n$stackTrace");
    }
    print("==========================================");

    return MaterialApp(
      title: 'Application Error',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      home: Scaffold(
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
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Text(
                  'The application could not start correctly. Please see the details below:',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: Colors.grey[400]!)),
                  child: SingleChildScrollView(
                    // In case error message is long
                    child: Text(
                      errorMessage,
                      style: TextStyle(color: Colors.grey[800]),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Please try restarting the application. If the problem persists, contact support.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
