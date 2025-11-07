
import 'app_state.dart';
import 'actions.dart';
AppState appReducer(AppState state, dynamic action) {
  List<Product> updated = state.products;
  // Nếu action thì taọ updated tương ứng
  if (action is IncrementAction) {
    updated = state.products.map((p) {
      if (p.id == action.productId) {
        return p.copyWith(quantity: p.quantity + 1);}
      return p;
    }).toList();
  } else if (action is DecrementAction) {
    updated = state.products.map((p) {
      if (p.id == action.productId && p.quantity > 0) {
        return p.copyWith(quantity: p.quantity - 1);
      }
      return p;
    }).toList();
  } else if (action is ResetAllAction) {
    updated = state.products.map((p) => p.copyWith(quantity: 0)).toList();
  }
  else if (action is UndoAction) {
    // Undo thì quay lại snapshot trước đó trong history
    if (state.currentIndex > 0 && state.history.isNotEmpty) {
      final prevSnapshot = state.history[state.currentIndex - 1];
      return state.copyWith(
        products: prevSnapshot.map((p) => p.copyWith()).toList(),
        currentIndex: state.currentIndex - 1,
      );
    }
    return state;
  } else if (action is RedoAction) {
    if (state.currentIndex < state.history.length - 1 && state.history.isNotEmpty)
    { final nextSnapshot = state.history[state.currentIndex + 1];
      return state.copyWith(
        products: nextSnapshot.map((p) => p.copyWith()).toList(),
        currentIndex: state.currentIndex + 1,
      );
    }
    return state;
  } else { // Trả về trạng thái
    return state;
  }
  // Các hành động như tăng/giảm/reset => đẩy danh sách sản phẩm (snapshot) vào history
  final newProducts = updated;
  final List<List<Product>> newHistory = List.from(state.history);
  final int cutoff = state.currentIndex;
  if (cutoff < newHistory.length - 1) {
    // Xóa các state sau chỉ số trạng thái hiện tại để thêm state mới
    newHistory.removeRange(cutoff + 1, newHistory.length);
  }
  // Thêm snapshot mới
  newHistory.add(newProducts.map((p) => p.copyWith()).toList());
  // Độ dài lịch sử max = 50
  const maxHistory = 50;
  if (newHistory.length > maxHistory) {
    newHistory.removeRange(0, newHistory.length - maxHistory);
  }
  final newIndex = newHistory.length - 1;
  return state.copyWith(
    products: newProducts,
    history: newHistory,
    currentIndex: newIndex,
  );
}
