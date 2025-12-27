import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/historical_data.dart';
import '../repositories/currency_repository.dart';

class GetHistoricalDataParams extends Equatable {
  final String from;
  final String to;
  final int days;

  const GetHistoricalDataParams({
    required this.from,
    required this.to,
    required this.days,
  });

  @override
  List<Object> get props => [from, to, days];
}

class GetHistoricalData implements UseCase<Result<List<HistoricalData>>, GetHistoricalDataParams> {
  final CurrencyRepository repository;

  GetHistoricalData(this.repository);

  @override
  Future<Result<List<HistoricalData>>> call(GetHistoricalDataParams params) async {
    return await repository.getHistoricalData(
      from: params.from,
      to: params.to,
      days: params.days,
    );
  }
}


