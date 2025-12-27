import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/conversion_result.dart';
import '../repositories/currency_repository.dart';

class ConvertCurrencyParams extends Equatable {
  final String from;
  final String to;
  final double amount;

  const ConvertCurrencyParams({
    required this.from,
    required this.to,
    required this.amount,
  });

  @override
  List<Object> get props => [from, to, amount];
}

class ConvertCurrency implements UseCase<Result<ConversionResult>, ConvertCurrencyParams> {
  final CurrencyRepository repository;

  ConvertCurrency(this.repository);

  @override
  Future<Result<ConversionResult>> call(ConvertCurrencyParams params) async {
    return await repository.convertCurrency(
      from: params.from,
      to: params.to,
      amount: params.amount,
    );
  }
}


