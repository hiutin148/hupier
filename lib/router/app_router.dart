import 'package:go_router/go_router.dart';
import 'package:hupier/features/account/presentation/pages/account_page.dart';
import 'package:hupier/features/account/presentation/pages/add_account_page.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/budget/presentation/pages/budget_page.dart';
import 'package:hupier/features/budget/presentation/pages/add_budget_page.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:hupier/features/category/presentation/pages/category_page.dart';
import 'package:hupier/features/category/presentation/pages/add_category_page.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/transaction/presentation/pages/transaction_page.dart';
import 'package:hupier/features/export/presentation/pages/export_report_page.dart';
import 'package:hupier/features/transaction/presentation/pages/add_transaction_page.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/splash/presentation/pages/splash_page.dart';
import 'package:hupier/router/main_screen.dart';

class AppRouter {
  static const String add = 'add';
  static const String splash = '/splash';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String transaction = '/transaction';
  static const String budget = '/budget';
  static const String account = '/account';
  static const String addTransaction = '/add-transaction';
  static const String addAccount = '$account/$add';
  static const String category = '/category';
  static const String addCategory = '$category/$add';
  static const String addBudget = '$budget/$add';
  static const String exportReport = '/export-report';

  static final router = GoRouter(
    initialLocation: splash,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: home, builder: (context, state) => DashboardPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: transaction,
                builder: (context, state) => TransactionPage(),
                routes: [
                  GoRoute(
                    path: add,
                    builder: (context, state) => AddTransactionPage(
                      transaction: state.extra as Transaction?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: budget,
                builder: (context, state) => BudgetPage(),
                routes: [
                  GoRoute(
                    path: add,
                    builder: (context, state) => AddBudgetPage(
                      budget: state.extra as Budget?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: account,
                builder: (context, state) => AccountPage(),
                routes: [
                  GoRoute(
                    path: add,
                    builder: (context, state) => AddAccountPage(
                      account: state.extra as Account?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.category,
                builder: (context, state) => CategoryPage(),
                routes: [
                  GoRoute(
                    path: add,
                    builder: (context, state) => AddCategoryPage(
                      category: state.extra as Category?,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: addTransaction,
        builder: (context, state) => AddTransactionPage(),
      ),
      GoRoute(
        path: exportReport,
        builder: (context, state) => ExportReportPage(),
      ),
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashPage(),
      ),
    ],
  );
}
