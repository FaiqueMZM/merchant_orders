import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/orders_repository.dart';

class AddRemarkState {
  const AddRemarkState({this.submitting = false, this.error});
  final bool submitting;
  final String? error;
}

class AddRemarkCubit extends Cubit<AddRemarkState> {
  AddRemarkCubit({
    required this._repository,
    required this.orderCode,
    required this.remarkedBy,
  }) : super(const AddRemarkState());

  final OrdersRepository _repository;
  final String orderCode;
  final String remarkedBy;

  Future<bool> submit(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || state.submitting) return false;

    emit(const AddRemarkState(submitting: true));
    try {
      await _repository.addRemark(
        orderCode: orderCode,
        text: clean,
        remarkedBy: remarkedBy,
      );
      if (isClosed) return true; 
      emit(const AddRemarkState());
      return true;
    } on OrdersException catch (e) {
      if (!isClosed) emit(AddRemarkState(error: e.message));
      return false;
    }
  }
}
