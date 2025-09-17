class Sector {
  final int id; final String name; final double price; final int available; final int sold; final int holds;
  Sector({required this.id, required this.name, required this.price, required this.available, required this.sold, required this.holds});
  factory Sector.fromJson(Map<String,dynamic> j)=>Sector(
    id:j['id'], name:j['name'], price:(j['price_eur'] as num).toDouble(), available:j['available'], sold:j['sold_count'], holds:j['hold_count']
  );
}
