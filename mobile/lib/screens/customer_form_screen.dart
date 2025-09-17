import 'package:flutter/material.dart';
import '../api.dart';

class CustomerFormScreen extends StatefulWidget { const CustomerFormScreen({super.key});
  @override State<CustomerFormScreen> createState()=>_CustomerFormScreenState(); }

class _CustomerFormScreenState extends State<CustomerFormScreen>{
  final formKey = GlobalKey<FormState>();
  String type = 'PRIVATE';
  final nameCtrl = TextEditingController();
  final companyCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final oibCtrl = TextEditingController();

  @override Widget build(BuildContext context){
    final args = ModalRoute.of(context)!.settings.arguments as Map<String,dynamic>;
    final orderId = args['orderId'] as int;
    final orderNo = args['orderNo'] as String;
    final sectorName = args['sectorName'] as String;
    final qty = args['qty'] as int;
    final total = args['total'] as num;

    return Scaffold(appBar: AppBar(title: const Text('Podaci o kupcu')),
      body: Padding(padding: const EdgeInsets.all(16), child: Form(key: formKey, child: ListView(children: [
        Text('Narudžba #$orderNo  •  $sectorName  •  $qty kom  •  ${total.toStringAsFixed(2)} €'),
        const SizedBox(height: 12),
        SegmentedButton<String>(segments: const [ButtonSegment(value:'PRIVATE', label: Text('Privatna')), ButtonSegment(value:'LEGAL', label: Text('Pravna'))], selected: {type}, onSelectionChanged: (s)=>setState(()=>type = s.first)),
        if (type=='PRIVATE') TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Ime i prezime'), validator: (v)=> (v==null||v.isEmpty)?'Obavezno':null),
        if (type=='LEGAL') TextFormField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Naziv tvrtke'), validator: (v)=> (v==null||v.isEmpty)?'Obavezno':null),
        TextFormField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Adresa'), validator: (v)=> (v==null||v.isEmpty)?'Obavezno':null),
        TextFormField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'E-mail'), validator: (v)=> (v==null||!v.contains('@'))?'Neispravan e-mail':null),
        TextFormField(controller: oibCtrl, decoration: const InputDecoration(labelText: 'OIB'), validator: (v)=> (v==null||v.isEmpty)?'Obavezno':null),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: () async {
          if (!formKey.currentState!.validate()) return;
          await saveCustomer(orderId, {
            'customerType': type,
            'fullName': type=='PRIVATE'? nameCtrl.text : null,
            'companyName': type=='LEGAL'? companyCtrl.text : null,
            'address': addressCtrl.text,
            'email': emailCtrl.text,
            'oib': oibCtrl.text
          });
          await sendEmail(orderId);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('E-mail poslan.')));
          Navigator.popUntil(context, ModalRoute.withName('/'));
        }, child: const Text('Spremi i pošalji mail'))
      ]))));
  }
}
