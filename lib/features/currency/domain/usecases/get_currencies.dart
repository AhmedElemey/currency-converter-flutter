import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/currency.dart';
import '../repositories/currency_repository.dart';

class GetCurrencies implements UseCase<Result<List<Currency>>, NoParams> {
  final CurrencyRepository repository;

  GetCurrencies(this.repository);

  @override
  Future<Result<List<Currency>>> call(NoParams params) async {
    return await repository.getCurrencies();
  }
}


