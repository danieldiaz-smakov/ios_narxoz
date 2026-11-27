import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>((event, emit) {
      final updatedItems = [...state.items, event.product];
      emit(CartState(items: updatedItems));
    });

    on<RemoveProductEvent>((event, emit) {
      final updatedItems = List<Product>.from(state.items);
      final index = updatedItems.indexWhere((p) => p.id == event.productId);
      if (index != -1) {
        updatedItems.removeAt(index);
      }
      emit(CartState(items: updatedItems));
    });

    on<ClearCartEvent>((event, emit) {
      emit(const CartState(items: []));
    });
  }
}