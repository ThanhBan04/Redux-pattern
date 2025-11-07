
class Product {
  final int id;
  final String name;
  final int quantity;
  Product({
    required this.id,
    required this.name,
    required this.quantity,
  });
  Product copyWith({int? id, String? name, int? quantity}) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
    );
  }
  @override
  String toString() => '$name:$quantity';
}
class AppState {
  final List<Product> products;
  final List<List<Product>> history;
  final int currentIndex;
  AppState({
    required this.products,
    required this.history,
    required this.currentIndex,});
  factory AppState.initial() {
    final initialProducts = [
      Product(id: 1, name: 'Phở: 30000 vnd/ 1 phần ', quantity: 0),
      Product(id: 2, name: 'Bún bò: 35000 vnd/ 1 phần', quantity: 0),
      Product(id: 3, name: 'Bánh mỳ: 15000 vnd/ 1 phần', quantity: 0),
    ];
    // Ban đầu thì lịch sử rỗng và chỉ số trạng thái = -1
    return AppState(products: initialProducts, history: [], currentIndex: -1);}
  AppState copyWith({
    List<Product>? products,
    List<List<Product>>? history,
    int? currentIndex,
  }) {
    return AppState(
      products: products ?? this.products,
      history: history ?? this.history,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }
  List<Product> snapshotProducts() =>
      products.map((p) => p.copyWith()).toList();
  @override
  String toString() => products.map((p) => p.toString()).join(', ');
}

