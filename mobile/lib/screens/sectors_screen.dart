import 'dart:math';
import 'package:flutter/material.dart';
import '../api.dart';
import '../models.dart';

class SectorsScreen extends StatefulWidget { const SectorsScreen({super.key});
  @override State<SectorsScreen> createState()=>_SectorsScreenState(); }

class _SectorsScreenState extends State<SectorsScreen>{
  List<Sector> sectors=[]; bool loading=true; String? error;
  @override void initState(){ super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final data = await fetchSectors();
      setState((){ sectors = data.map((j)=>Sector.fromJson(j)).toList(); loading=false; });
    } catch (e) {
      setState((){ error = e.toString(); loading=false; });
    }
  }

  void _createOrder(Sector s) async {
    final qty = await showDialog<int>(context: context, builder: (ctx){
      int v=1; return AlertDialog(title: Text('Količina (${s.name})'), content: StatefulBuilder(
        builder: (c, set){ return Row(mainAxisAlignment: MainAxisAlignment.center, children:[
          IconButton(onPressed: ()=>set(()=>v=max(1,v-1)), icon: const Icon(Icons.remove)),
          Text('$v', style: const TextStyle(fontSize: 18)),
          IconButton(onPressed: ()=>set(()=>v=min(10,v+1)), icon: const Icon(Icons.add)),
        ]); }), actions:[
          TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text('Odustani')),
          ElevatedButton(onPressed: ()=>Navigator.pop(ctx,v), child: const Text('Potvrdi'))
        ]);
    });
    if (qty==null) return;
    try {
      final r = await createOrder(s.id, qty);
      if (!context.mounted) return;
      Navigator.pushNamed(context, '/customer', arguments: {'orderId': r['id'], 'orderNo': r['orderNo'], 'sectorName': r['sectorName'], 'qty': r['qty'], 'total': r['total']});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override Widget build(BuildContext context){
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error!=null) return Center(child: Text(error!));
    return RefreshIndicator(onRefresh: _load, child: ListView.separated(separatorBuilder: (_, __)=>const Divider(), itemCount: sectors.length, itemBuilder: (ctx,i){ final s=sectors[i];
      return ListTile(title: Text('${s.name}'), subtitle: Text('Dostupno: ${s.available}  •  Cijena: ${s.price.toStringAsFixed(2)} €'),
        trailing: ElevatedButton(onPressed: s.available>0?()=>_createOrder(s):null, child: const Text('Odaberi')));
    }));
  }
}
