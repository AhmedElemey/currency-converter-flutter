import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_currencies.dart';
import '../../../../../core/usecases/usecase.dart';
import 'currency_list_event.dart';
import 'currency_list_state.dart';

class CurrencyListBloc extends Bloc<CurrencyListEvent, CurrencyListState> {
  final GetCurrencies getCurrencies;

  CurrencyListBloc({required this.getCurrencies}) : super(CurrencyListInitial()) {
    on<LoadCurrencies>(_onLoadCurrencies);
  }

  Future<void> _onLoadCurrencies(
    LoadCurrencies event,
    Emitter<CurrencyListState> emit,
  ) async {
    emit(CurrencyListLoading());
    
    final result = await getCurrencies(NoParams());
    
    result.fold(
      (currencies) => emit(CurrencyListLoaded(currencies)),
      (failure) => emit(CurrencyListError(failure.message)),
    );
  }
}

