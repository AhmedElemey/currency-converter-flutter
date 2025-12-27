import 'package:equatable/equatable.dart';

abstract class CurrencyConverterEvent extends Equatable {
  const CurrencyConverterEvent();

  @override
  List<Object> get props => [];
}

class ConvertCurrency extends CurrencyConverterEvent {
  final String from;
  final String to;
  final double amount;

  const ConvertCurrency({
    required this.from,
    required this.to,
    required this.amount,
  });

  @override
  List<Object> get props => [from, to, amount];
}

class SwapCurrencies extends CurrencyConverterEvent {
  const SwapCurrencies();
}


