import 'package:equatable/equatable.dart';

class HistoricalData extends Equatable {
  final String currencyPair;
  final DateTime date;
  final double rate;

  const HistoricalData({
    required this.currencyPair,
    required this.date,
    required this.rate,
  });

  @override
  List<Object> get props => [currencyPair, date, rate];
}


