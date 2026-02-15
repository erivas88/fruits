class Item {
  final String name;
  final String type;
  final String image;
  bool bought;

  Item({
    required this.name,
    required this.type,
    required this.image,
    this.bought = false,
  });

  factory Item.fromMap(Map<String, String> m) =>
      Item(name: m['name']!, type: m['type']!, image: m['image']!);

  Map<String, dynamic> toJson() => {
    "name": name,
    "type": type,
    "image": image,
    "bought": bought,
  };

  factory Item.fromJson(Map<String, dynamic> j) => Item(
    name: j['name'],
    type: j['type'],
    image: j['image'],
    bought: j['bought'] ?? false,
  );
}
