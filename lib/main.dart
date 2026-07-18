import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/features/account/presentation/pages/account_page.dart';
import 'package:hupier/router/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: ProviderScope(
        child: MaterialApp.router(
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
