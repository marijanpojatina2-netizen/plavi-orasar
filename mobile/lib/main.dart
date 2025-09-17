import 'package:flutter/material.dart';
import 'screens/sectors_screen.dart';
import 'screens/customer_form_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/dashboard_screen.dart';

void main() { runApp(const App()); }

class App extends StatelessWidget {
  const App({super.key});
  @override Widget build(BuildContext context){
    return MaterialApp(title: 'Plavi Orašar', theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      routes: {
        '/': (_)=> const Scaffold(body: _Tabs()),
        '/customer': (_)=> const CustomerFormScreen(),
      });
  }
}

class _Tabs extends StatefulWidget { const _Tabs({super.key}); @override State<_Tabs> createState()=>_TabsState(); }
class _TabsState extends State<_Tabs>{ int i=0;
  final pages=[ const SectorsScreen(), const OrdersScreen(), const DashboardScreen() ];
  @override Widget build(BuildContext context){
    return Scaffold(body: pages[i], bottomNavigationBar: NavigationBar(selectedIndex: i, onDestinationSelected: (v)=>setState(()=>i=v), destinations: const [
      NavigationDestination(icon: Icon(Icons.event_seat), label: 'Sektori'),
      NavigationDestination(icon: Icon(Icons.list_alt), label: 'Narudžbe'),
      NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    ]));
  }
}
