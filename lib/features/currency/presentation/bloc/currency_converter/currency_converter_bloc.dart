import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/convert_currency.dart' as domain;
import 'currency_converter_event.dart';
import 'currency_converter_state.dart';

class CurrencyConverterBloc extends Bloc<CurrencyConverterEvent, CurrencyConverterState> {
  final domain.ConvertCurrency convertCurrency;

  CurrencyConverterBloc({required this.convertCurrency})
      : super(const CurrencyConverterInitial()) {
    on<ConvertCurrency>(_onConvertCurrency);
    on<SwapCurrencies>(_onSwapCurrencies);
  }

  Future<void> _onConvertCurrency(
    ConvertCurrency event,
    Emitter<CurrencyConverterState> emit,
  ) async {
    if (event.amount <= 0) {
      emit(CurrencyConverterError('Amount must be greater than 0'));
      return;
    }

    emit(CurrencyConverterLoading(
      fromCurrency: event.from,
      toCurrency: event.to,
      amount: event.amount,
    ));

    final result = await convertCurrency(domain.ConvertCurrencyParams(
      from: event.from,
      to: event.to,
      amount: event.amount,
    ));

    result.fold(
      (conversionResult) => emit(CurrencyConverterLoaded(conversionResult)),
      (failure) => emit(CurrencyConverterError(failure.message)),
    );
  }

  void _onSwapCurrencies(
    SwapCurrencies event,
    Emitter<CurrencyConverterState> emit,
  ) {
    final currentState = state;
    if (currentState is CurrencyConverterInitial) {
      emit(CurrencyConverterInitial(
        fromCurrency: currentState.toCurrency,
        toCurrency: currentState.fromCurrency,
        amount: currentState.amount,
      ));
    } else if (currentState is CurrencyConverterLoaded) {
      final newState = CurrencyConverterInitial(
        fromCurrency: currentState.result.toCurrency,
        toCurrency: currentState.result.fromCurrency,
        amount: currentState.result.amount,
      );
      emit(newState);
      // Trigger conversion with swapped currencies
      add(ConvertCurrency(
        from: newState.fromCurrency,
        to: newState.toCurrency,
        amount: newState.amount,
      ));
    }
  }
}

