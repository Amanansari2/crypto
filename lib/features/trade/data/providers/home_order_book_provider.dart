// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../market/data/models/order_book_model.dart';
// import '../../data/repositories/home_order_book_repository.dart';
//
// final homeOrderBookProvider =
// StreamNotifierProvider.autoDispose
//     .family<HomeOrderBookNotifier, OrderBookModel, String>(
//   HomeOrderBookNotifier.new,
// );
//
// class HomeOrderBookNotifier
//     extends StreamNotifier<OrderBookModel> {
//   final String symbol;
//
//   HomeOrderBookNotifier(this.symbol);
//
//   final HomeOrderBookRepository _repository =
//   HomeOrderBookRepository();
//
//   @override
//   Stream<OrderBookModel> build() {
//     ref.onDispose(() {
//       _repository.unsubscribe(symbol);
//     });
//
//     return _repository.orderBook(symbol);
//   }
// }



import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../market/data/models/order_book_model.dart';
import '../../data/repositories/home_order_book_repository.dart';

final homeOrderBookProvider =
StreamNotifierProvider.autoDispose
    .family<HomeOrderBookNotifier, OrderBookModel, String>(
  HomeOrderBookNotifier.new,
);

class HomeOrderBookNotifier extends StreamNotifier<OrderBookModel> {
  final String symbol;

  HomeOrderBookNotifier(this.symbol);

  final HomeOrderBookRepository _repository =
  HomeOrderBookRepository();

  @override
  Stream<OrderBookModel> build() {
    ref.onDispose(() {
      _repository.unsubscribe(symbol);
    });

    final source = _repository.orderBook(symbol);

    return _throttleOrderBook(
      source,
      const Duration(milliseconds: 1500),
    );
  }
}

Stream<OrderBookModel> _throttleOrderBook(
    Stream<OrderBookModel> source,
    Duration interval,
    ) {
  late StreamController<OrderBookModel> controller;

  StreamSubscription<OrderBookModel>? subscription;
  Timer? timer;

  OrderBookModel? latest;
  bool hasPending = false;
  bool hasEmittedFirst = false;

  controller = StreamController<OrderBookModel>(
    onListen: () {
      timer = Timer.periodic(interval, (_) {
        if (hasPending && latest != null) {
          controller.add(latest!);
          hasPending = false;
        }
      });

      subscription = source.listen(
            (value) {
          if (!hasEmittedFirst) {
            controller.add(value);
            hasEmittedFirst = true;
          } else {
            latest = value;
            hasPending = true;
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          controller.addError(error, stackTrace);
        },
        onDone: () {
          timer?.cancel();

          if (hasPending && latest != null) {
            controller.add(latest!);
            hasPending = false;
          }

          controller.close();
        },
      );
    },
    onCancel: () async {
      timer?.cancel();
      await subscription?.cancel();
    },
  );

  return controller.stream;
}
