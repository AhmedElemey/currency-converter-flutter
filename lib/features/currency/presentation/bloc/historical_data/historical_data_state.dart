import 'package:equatable/equatable.dart';
import '../../../domain/entities/historical_data.dart';

abstract class HistoricalDataState extends Equatable {
  const HistoricalDataState();

  @override
  List<Object> get props => [];
}

class HistoricalDataInitial extends HistoricalDataState {}

class HistoricalDataLoading extends HistoricalDataState {}

class HistoricalDataLoaded extends HistoricalDataState {
  final List<HistoricalData> data;

  const HistoricalDataLoaded(this.data);

  @override
  List<Object> get props => [data];
}

class HistoricalDataError extends HistoricalDataState {
  final String message;

  const HistoricalDataError(this.message);

  @override
  List<Object> get props => [message];
}

