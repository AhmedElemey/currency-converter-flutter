import '../../../../core/utils/result.dart';
import '../entities/currency.dart';
import '../entities/conversion_result.dart';
import '../entities/historical_data.dart';

abstract class CurrencyRepository {
  Future<Result<List<Currency>>> getCurrencies();
  Future<Result<ConversionResult>> convertCurrency({
    required String from,
    required String to,
    required double amount,
  });
  Future<Result<List<HistoricalData>>> getHistoricalData({
    required String from,
    required String to,
    required int days,
  });
}


