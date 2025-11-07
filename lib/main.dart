
import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import 'redux/app_state.dart';
import 'redux/actions.dart';
import 'redux/reducers.dart';
import 'redux/middleware.dart';
void main() {
  final store = Store<AppState>(
    appReducer,
    initialState: AppState.initial(),
    middleware: [
      loggingMiddleware,
      asyncMiddleware,
    ],
  );
  runApp(MyApp(store: store));
}
class MyApp extends StatelessWidget {
  final Store<AppState> store;
  const MyApp({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    return StoreProvider<AppState>(
      store: store,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Redux',
        theme: ThemeData(primarySwatch: Colors.teal),
        home: const ProductScreen(),
      ),
    );
  }
}
class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // StoreBuilder:
    return StoreBuilder<AppState>(
      builder: (context, store) {
        final total = store.state.products.fold<int>(0, (s, p) => s + p.quantity);
        final canUndo = store.state.currentIndex > 0;
        final canRedo = store.state.currentIndex < store.state.history.length - 1
                        && store.state.history.isNotEmpty;
        return Scaffold(
          appBar: AppBar(
            title: const Text(' Việt Quán ',
            style:  TextStyle(
              fontWeight: FontWeight.bold,
            ),),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Reset all',
                onPressed: () => store.dispatch(ResetAllAction()),
              ),
            ],
          ),
          body: Column(
            children: [
              // Hàng trạng thái đầu (hiển thị tổng số lượng và undo/redo)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Text('Tổng số lượng: $total', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.undo),
                      tooltip: 'Undo',
                      onPressed: canUndo ? () => store.dispatch(UndoAction()) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.redo),
                      tooltip: 'Redo',
                      onPressed: canRedo ? () => store.dispatch(RedoAction()) : null,
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _showHistorySheet(context, store),
                      child: const Text('History'),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),
              // Danh sách sản phẩm qua StoreConnector
              Expanded(
                child: StoreConnector<AppState, List<Product>>(
                  converter: (store) => store.state.products,
                  builder: (context, products) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final p = products[i];
                        return Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                      onPressed: () => store.dispatch(DecrementAction(p.id)),
                                    ),
                                    Text('${p.quantity}', style: const TextStyle(fontSize: 16)),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                      onPressed: () {store.dispatch(AsyncIncrementAction(p.id));
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showHistorySheet(BuildContext context, Store<AppState> store) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        final history = store.state.history;
        final idx = store.state.currentIndex;
        return SizedBox(
          height: 360,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text('History (${history.length}) - currentIndex: $idx', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (context, i) {
                    final snap = history[i];
                    final snapText = snap.map((p) => '${p.name}:${p.quantity}').join(', ');
                    return ListTile(
                      title: Text('Snapshot #$i'),
                      subtitle: Text(snapText, maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: i == store.state.currentIndex ? const Icon(Icons.check, color: Colors.green) : null,
                      onTap: () {

                        final target = i;
                        final current = store.state.currentIndex;
                        if (target == current) return;
                        if (target < current) {
                          for (int k = 0; k < current - target; k++) {
                            store.dispatch(UndoAction());
                          }
                        } else {
                          for (int k = 0; k < target - current; k++) {
                            store.dispatch(RedoAction());
                          }
                        }
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
