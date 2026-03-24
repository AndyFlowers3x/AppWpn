class ShoppingItem {
  final String id;
  final String name;
  final String category;
  final bool isChecked;

  ShoppingItem({
    required this.id,
    required this.name,
    this.category = 'Other',
    this.isChecked = false,
  });

  ShoppingItem copyWith({
    String? name,
    String? category,
    bool? isChecked,
  }) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}
