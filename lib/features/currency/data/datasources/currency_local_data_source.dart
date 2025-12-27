import 'package:sqflite/sqflite.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/failures.dart';
import '../models/currency_model.dart';
import '../models/historical_data_model.dart';

abstract class CurrencyLocalDataSource {
  Future<List<CurrencyModel>> getCachedCurrencies();
  Future<void> cacheCurrencies(List<CurrencyModel> currencies);
  Future<List<HistoricalDataModel>> getCachedHistoricalData(String currencyPair);
  Future<void> cacheHistoricalData(List<HistoricalDataModel> historicalData);
}

class CurrencyLocalDataSourceImpl implements CurrencyLocalDataSource {
  final Database database;

  CurrencyLocalDataSourceImpl(this.database);

  @override
  Future<List<CurrencyModel>> getCachedCurrencies() async {
    try {
      final List<Map<String, dynamic>> maps = await database.query(
        ApiConstants.currenciesTable,
      );

      return List.generate(maps.length, (i) {
        return CurrencyModel.fromMap(maps[i]);
      });
    } catch (e) {
      throw CacheFailure('Failed to load cached currencies: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheCurrencies(List<CurrencyModel> currencies) async {
    try {
      final batch = database.batch();
      
      // Clear existing data
      await database.delete(ApiConstants.currenciesTable);
      
      // Insert new data
      for (var currency in currencies) {
        batch.insert(
          ApiConstants.currenciesTable,
          currency.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      
      await batch.commit(noResult: true);
    } catch (e) {
      throw CacheFailure('Failed to cache currencies: ${e.toString()}');
    }
  }

  @override
  Future<List<HistoricalDataModel>> getCachedHistoricalData(String currencyPair) async {
    try {
      final List<Map<String, dynamic>> maps = await database.query(
        ApiConstants.historicalDataTable,
        where: 'currencyPair = ?',
        whereArgs: [currencyPair],
        orderBy: 'date DESC',
      );

      return List.generate(maps.length, (i) {
        return HistoricalDataModel.fromMap(maps[i]);
      });
    } catch (e) {
      throw CacheFailure('Failed to load cached historical data: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheHistoricalData(List<HistoricalDataModel> historicalData) async {
    try {
      final batch = database.batch();
      
      // Clear existing data for this currency pair
      if (historicalData.isNotEmpty) {
        await database.delete(
          ApiConstants.historicalDataTable,
          where: 'currencyPair = ?',
          whereArgs: [historicalData.first.currencyPair],
        );
      }
      
      // Insert new data
      for (var data in historicalData) {
        batch.insert(
          ApiConstants.historicalDataTable,
          data.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      
      await batch.commit(noResult: true);
    } catch (e) {
      throw CacheFailure('Failed to cache historical data: ${e.toString()}');
    }
  }
}


