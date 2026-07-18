import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/router/app_router.dart';

import '../providers/account/account_provider.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  void _goToAdd(BuildContext context) {
    context.go(AppRouter.addAccount);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text("Accounts")),
      body: state.when(
        data: (data) {
          return CustomScrollView(
            slivers: [
              SliverList.builder(
                itemCount: data.accounts.length,
                itemBuilder: (context, index) =>
                    ListTile(title: Text(data.accounts[index].name ?? "")),
              ),
              SliverToBoxAdapter(
                child: AppButton(
                  label: 'Thêm ví',
                  onPressed: () => _goToAdd(context),
                  variant: AppButtonVariant.outline,
                ),
              ),
            ],
          );
        },
        error: (error, stackTrace) {
          return Text(error.toString());
        },
        loading: () {
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
