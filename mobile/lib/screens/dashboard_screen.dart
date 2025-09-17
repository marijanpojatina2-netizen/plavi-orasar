import 'package:flutter/material.dart';
import '../api.dart';

class DashboardScreen extends StatefulWidget { const DashboardScreen({super.key});
  @override State<DashboardScreen> createState()=>_DashboardScreenState(); }

class _DashboardScreenState extends State<DashboardScreen>{
  List<Map<String,dynamic>> sectors=[]; bool loading=true;
  Future<void> _load() async { final data = await fetchSectors(); setState(()=>{sectors=data.cast<Map<String,dynamic>>(), loading=false}); }
  @override void initState(){ super.initState(); _load(); }

  @override Widget build(BuildContext context){
    if (loading) return const Center(child: CircularProgressIndicator());
    int sold = sectors.fold(0, (a,b)=> a + (b['sold_count'] as int));
    int available = sectors.fold(0, (a,b)=> a + (b['available'] as int));
    return RefreshIndicator(onRefresh: _load, child: ListView(children:[
      ListTile(title: const Text('Ukupno prodano'), trailing: Text('$sold')),
      ListTile(title: const Text('Ukupno preostalo'), trailing: Text('$available')),
      const Divider(),
      ...sectors.map((s)=>ListTile(title: Text(s['name']), subtitle: Text('Prodano: ${s['sold_count']}  •  Preostalo: ${s['available']}')))
    ]));
  }
}
