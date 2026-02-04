import 'package:flutter/material.dart';

class InitialSyncScreen extends StatelessWidget {
  const InitialSyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("Performing initial synchronization..."),
          ],
        ),
      ),
    );
  }
}
