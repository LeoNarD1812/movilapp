import 'package:appmovilaes/models/menu_item_model.dart'; // RUTA CORREGIDA

class MenuGroupModel {
  final int id;
  final String name;
  final String icon;
  final String? path;
  final bool expandedByDefault;
  final List<MenuItemModel> items;

  MenuGroupModel({
    required this.id,
    required this.name,
    required this.icon,
    this.path,
    required this.expandedByDefault,
    required this.items,
  });

  factory MenuGroupModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List;
    List<MenuItemModel> items = itemsList.map((i) => MenuItemModel.fromJson(i)).toList();

    return MenuGroupModel(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      path: json['path'],
      expandedByDefault: json['expandedByDefault'],
      items: items,
    );
  }
}
