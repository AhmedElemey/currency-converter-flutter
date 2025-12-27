import 'package:equatable/equatable.dart';
import '../../../domain/entities/conversion_result.dart';

abstract class CurrencyConverterState extends Equatable {
  const CurrencyConverterState();

  @override
  List<Object> get props => [];
}

class CurrencyConverterInitial extends CurrencyConverterState {
  final String fromCurrency;
  final String toCurrency;
  final double amount;

  const CurrencyConverterInitial({
    this.fromCurrency = 'USD',
    this.toCurrency = 'EGP',
    this.amount = 1.0,
  });

  @override
  List<Object> get props => [fromCurrency, toCurrency, amount];
}

class CurrencyConverterLoading extends CurrencyConverterState {
  final String fromCurrency;
  final String toCurrency;
  final double amount;

  const CurrencyConverterLoading({
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
  });

  @override
  List<Object> get props => [fromCurrency, toCurrency, amount];
}

class CurrencyConverterLoaded extends CurrencyConverterState {
  final ConversionResult result;

  const CurrencyConverterLoaded(this.result);

  @override
  List<Object> get props => [result];
}

class CurrencyConverterError extends CurrencyConverterState {
  final String message;

  const CurrencyConverterError(this.message);

  @override
  List<Object> get props => [message];
}

