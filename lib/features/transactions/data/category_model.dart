class CategoryModel {
  final int? id;
  final String name;
  final String type; // 'income' or 'expense'
  final String iconKey;
  final String colorHex;

  const CategoryModel({
    this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorHex,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      iconKey: map['icon_key'] as String,
      colorHex: map['color_hex'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'icon_key': iconKey,
      'color_hex': colorHex,
    };
  }
}