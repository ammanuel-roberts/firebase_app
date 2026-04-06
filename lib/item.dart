class Item {
  String id;
  String name;
  int qty;
  double price;

  Item({
    this.id = '',
    required this.name,
    required this.qty,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    Map<String, dynamic> data = {};
    data['name'] = name;
    data['qty'] = qty;
    data['price'] = price;
    return data;
  }

  static Item fromMap(String id, Map<String, dynamic> data) {
    Item temp = Item(
      id: id,
      name: data['name'] ?? '',
      qty: data['qty'] ?? 0,
      price: (data['price'] ?? 0).toDouble(),
    );
    return temp;
  }
}