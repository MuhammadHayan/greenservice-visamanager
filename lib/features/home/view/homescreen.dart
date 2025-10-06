import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/features/auth/viewmodel/auth_viewmodel.dart';

class Homescreen extends StatelessWidget {
  const Homescreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => auth.logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(child: Text("Home")),
    );
  }
}
