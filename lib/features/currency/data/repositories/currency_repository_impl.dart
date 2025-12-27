import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/currency.dart';
import '../../domain/entities/conversion_result.dart';
import '../../domain/entities/historical_data.dart';
import '../../domain/repositories/currency_repository.dart';
import '../datasources/currency_remote_data_source.dart';
import '../datasources/currency_local_data_source.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  final CurrencyRemoteDataSource remoteDataSource;
  final CurrencyLocalDataSource localDataSource;

  CurrencyRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Result<List<Currency>>> getCurrencies() async {
    try {
      // Always try to fetch from remote first to get latest data
      try {
        final currencies = await remoteDataSource.getCurrencies();
        
        // Cache the currencies
        try {
          await localDataSource.cacheCurrencies(currencies);
        } catch (e) {
          // Log error but don't fail the request
        }

        return Success(currencies);
      } catch (e) {
        // If remote fetch fails, try cache as fallback
        try {
          final cachedCurrencies = await localDataSource.getCachedCurrencies();
          if (cachedCurrencies.isNotEmpty) {
            return Success(cachedCurrencies);
          }
        } catch (cacheError) {
          // Cache also failed
        }
        // Re-throw the original error if both fail
        rethrow;
      }
    } on NetworkFailure catch (e) {
      // If network fails, try cache as fallback
      try {
        final cachedCurrencies = await localDataSource.getCachedCurrencies();
        if (cachedCurrencies.isNotEmpty) {
          return Success(cachedCurrencies);
        }
      } catch (e) {
        return Error(NetworkFailure('No internet connection and no cached data available'));
      }
      return Error(e);
    } on ServerFailure catch (e) {
      // Try cache as fallback even for server errors
      try {
        final cachedCurrencies = await localDataSource.getCachedCurrencies();
        if (cachedCurrencies.isNotEmpty) {
          return Success(cachedCurrencies);
        }
      } catch (e) {
        // Cache failed, return server error
      }
      return Error(e);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<ConversionResult>> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      final result = await remoteDataSource.convertCurrency(
        from: from,
        to: to,
        amount: amount,
      );
      return Success(result);
    } on NetworkFailure catch (e) {
      return Error(e);
    } on ServerFailure catch (e) {
      return Error(e);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<HistoricalData>>> getHistoricalData({
    required String from,
    required String to,
    required int days,
  }) async {
    try {
      final currencyPair = '${from}_$to';
      
      // Try to get from cache first
      try {
        final cachedData = await localDataSource.getCachedHistoricalData(currencyPair);
        if (cachedData.length >= days) {
          return Success(cachedData.take(days).toList());
        }
      } catch (e) {
        // If cache fails, continue to fetch from remote
      }

      // Fetch from remote
      final historicalData = await remoteDataSource.getHistoricalData(
        from: from,
        to: to,
        days: days,
      );
      
      // Cache the historical data
      try {
        await localDataSource.cacheHistoricalData(historicalData);
      } catch (e) {
        // Log error but don't fail the request
      }

      return Success(historicalData);
    } on NetworkFailure catch (e) {
      // If network fails, try cache again
      try {
        final currencyPair = '${from}_$to';
        final cachedData = await localDataSource.getCachedHistoricalData(currencyPair);
        if (cachedData.isNotEmpty) {
          return Success(cachedData.take(days).toList());
        }
      } catch (e) {
        return Error(NetworkFailure('No internet connection and no cached data available'));
      }
      return Error(e);
    } on ServerFailure catch (e) {
      return Error(e);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}

