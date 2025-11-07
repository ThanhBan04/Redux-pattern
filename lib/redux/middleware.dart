
import 'dart:async';
import 'package:redux/redux.dart';
import 'app_state.dart';
import 'actions.dart';
void loggingMiddleware(Store<AppState> store, dynamic action, NextDispatcher next) {
  final now = DateTime.now();
  final time = "${now.hour.toString().padLeft(2,'0')}:"
      "${now.minute.toString().padLeft(2,'0')}:"
      "${now.second.toString().padLeft(2,'0')}";
  print("[$time]  Dispatching ${action.runtimeType}");
  next(action);
  print("[$time]  New state: ${store.state}");
}
void asyncMiddleware(Store<AppState> store, dynamic action, NextDispatcher next) {
  if (action is AsyncIncrementAction) {
    Future.delayed(const Duration(milliseconds: 700), () {
      store.dispatch(IncrementAction(action.productId));
    });
    next(action);
    return;
  }
next(action);
}
