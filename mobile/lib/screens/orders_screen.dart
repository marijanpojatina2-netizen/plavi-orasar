import 'package:flutter/material.dart';
import '../api.dart';

class OrdersScreen extends StatefulWidget { const OrdersScreen({super.key});
  @override State<OrdersScreen> createState()=>_OrdersScreenState(); }

class _OrdersScreenState extends State<OrdersScreen>{
  List<dynamic> orders=[]; bool loading=true;
  Future<void> _load() async { final r = await listOrders(); setState(()=>{orders=r, loading=false}); }
  @override void initState(){ super.initState(); _load(); }

  @override Widget build(BuildContext context){
    if (loading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(onRefresh: _load, child: ListView.separated(itemCount: orders.length, separatorBuilder: (_, __)=>const Divider(), itemBuilder: (ctx,i){ final o=orders[i] as Map;
      return ListTile(title: Text('Narudžba #${o['order_no']} • ${o['status']}'), subtitle: Text('Qty: ${o['qty']}  •  Sector ID: ${o['sector_id']}'), trailing: Wrap(spacing:8, children:[
        TextButton(onPressed: () async { await remind(o['id']); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Podsjetnik poslan.'))); }, child: const Text('Podsjeti')),
        TextButton(onPressed: () async { await cancelOrder(o['id']); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stornirano.'))); _load(); }, child: const Text('Storno')),
      ]));
    }));
  }
}
