import 'package:flutter/material.dart';

import '../transactions/transaction_form_page.dart';
import 'budgets_tab.dart';
import 'dashboard_tab.dart';
import 'goals_tab.dart';
import 'profile_tab.dart';
import 'transactions_tab.dart';

/// Signed-in shell with five tabs.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _titles = ['Aperçu', 'Transactions', 'Budgets', 'Objectifs', 'Profil'];
  static const _tabs = [
    DashboardTab(),
    TransactionsTab(),
    BudgetsTab(),
    GoalsTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: _tabs[_index],
      floatingActionButton: switch (_index) {
        0 || 1 => FloatingActionButton.extended(
            onPressed: () => TransactionFormPage.open(context),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter'),
          ),
        3 => FloatingActionButton.extended(
            onPressed: () => GoalsTab.addGoal(context),
            icon: const Icon(Icons.flag_outlined),
            label: const Text('Objectif'),
          ),
        _ => null,
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Aperçu'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Transactions'),
          NavigationDestination(icon: Icon(Icons.savings_outlined), label: 'Budgets'),
          NavigationDestination(icon: Icon(Icons.flag_outlined), label: 'Objectifs'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}