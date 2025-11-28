class MenuItemModel {
  final int id;
  final String label;
  final String path;
  final String icon;

  MenuItemModel({
    required this.id,
    required this.label,
    required this.path,
    required this.icon,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'],
      label: json['label'],
      path: json['path'],
      icon: json['icon'],
    );
  }
}
