
class IncrementAction {
  final int productId;
  IncrementAction(this.productId);
}
class DecrementAction {
  final int productId;
  DecrementAction(this.productId);
}
class ResetAllAction {}
class UndoAction {}
class RedoAction {}
class AsyncIncrementAction {
  final int productId;
  AsyncIncrementAction(this.productId);
}

