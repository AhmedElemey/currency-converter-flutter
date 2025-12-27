import 'package:equatable/equatable.dart';

abstract class HistoricalDataEvent extends Equatable {
  const HistoricalDataEvent();

  @override
  List<Object> get props => [];
}

class LoadHistoricalData extends HistoricalDataEvent {
  final String from;
  final String to;
  final int days;

  const LoadHistoricalData({
    required this.from,
    required this.to,
    this.days = 7,
  });

  @override
  List<Object> get props => [from, to, days];
}


