import 'package:equatable/equatable.dart';

class ConversionResult extends Equatable {
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double convertedAmount;
  final double exchangeRate;

  const ConversionResult({
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.convertedAmount,
    required this.exchangeRate,
  });

  @override
  List<Object> get props => [fromCurrency, toCurrency, amount, convertedAmount, exchangeRate];
}


