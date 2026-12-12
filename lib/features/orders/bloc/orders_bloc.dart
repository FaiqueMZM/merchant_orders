import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/order_models.dart';
import '../data/order_status.dart';
import '../data/orders_repository.dart';

// Events
sealed class OrdersEvent {}

class OrdersStarted extends OrdersEvent {}

// States
sealed class OrdersState {}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  OrdersLoaded(this.orders);
  final List<Order> orders;

  int countFor(OrderStatus? status) => status == null
      ? orders.length
      : orders.where((o) => o.status == status).length;

  Order? byCode(String code) {
    for (final order in orders) {
      if (order.code == code) return order;
    }
    return null;
  }
}

class OrdersFailure extends OrdersState {
  OrdersFailure(this.message);
  final String message;
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._repository) : super(OrdersInitial()) {
    on<OrdersStarted>(_onStarted);
  }

  final OrdersRepository _repository;

  Future<void> _onStarted(
    OrdersStarted event,
    Emitter<OrdersState> emit,
  ) async {
    emit(OrdersLoading());
    await emit.forEach<List<Order>>(
      _repository.watchOrders(),
      onData: OrdersLoaded.new,
      onError: (error, _) => OrdersFailure(
        error is OrdersException ? error.message : 'Could not load orders.',
      ),
    );
  }
}
