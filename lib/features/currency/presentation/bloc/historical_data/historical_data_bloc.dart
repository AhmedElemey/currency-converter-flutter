import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_historical_data.dart';
import 'historical_data_event.dart';
import 'historical_data_state.dart';

class HistoricalDataBloc extends Bloc<HistoricalDataEvent, HistoricalDataState> {
  final GetHistoricalData getHistoricalData;

  HistoricalDataBloc({required this.getHistoricalData}) : super(HistoricalDataInitial()) {
    on<LoadHistoricalData>(_onLoadHistoricalData);
  }

  Future<void> _onLoadHistoricalData(
    LoadHistoricalData event,
    Emitter<HistoricalDataState> emit,
  ) async {
    emit(HistoricalDataLoading());

    final result = await getHistoricalData(GetHistoricalDataParams(
      from: event.from,
      to: event.to,
      days: event.days,
    ));

    result.fold(
      (data) => emit(HistoricalDataLoaded(data)),
      (failure) => emit(HistoricalDataError(failure.message)),
    );
  }
}

