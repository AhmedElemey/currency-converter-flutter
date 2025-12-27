import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/currency/data/datasources/currency_local_data_source.dart';
import '../../features/currency/data/datasources/currency_remote_data_source.dart';
import '../../features/currency/data/datasources/database_helper.dart';
import '../../features/currency/data/repositories/currency_repository_impl.dart';
import '../../features/currency/domain/repositories/currency_repository.dart';
import '../../features/currency/domain/usecases/convert_currency.dart' as domain;
import '../../features/currency/domain/usecases/get_currencies.dart';
import '../../features/currency/domain/usecases/get_historical_data.dart';
import '../../features/currency/presentation/bloc/currency_converter/currency_converter_bloc.dart';
import '../../features/currency/presentation/bloc/currency_list/currency_list_bloc.dart';
import '../../features/currency/presentation/bloc/historical_data/historical_data_bloc.dart';
import '../constants/api_constants.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  // Database
  final database = await DatabaseHelper.instance.database;
  getIt.registerLazySingleton<Database>(() => database);

  // Dio
  getIt.registerLazySingleton<Dio>(() => Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      )));

  // Data Sources
  getIt.registerLazySingleton<CurrencyRemoteDataSource>(
    () => CurrencyRemoteDataSourceImpl(getIt<Dio>()),
  );
  getIt.registerLazySingleton<CurrencyLocalDataSource>(
    () => CurrencyLocalDataSourceImpl(getIt<Database>()),
  );

  // Repository
  getIt.registerLazySingleton<CurrencyRepository>(
    () => CurrencyRepositoryImpl(
      remoteDataSource: getIt<CurrencyRemoteDataSource>(),
      localDataSource: getIt<CurrencyLocalDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton(() => GetCurrencies(getIt<CurrencyRepository>()));
  getIt.registerLazySingleton(() => domain.ConvertCurrency(getIt<CurrencyRepository>()));
  getIt.registerLazySingleton(() => GetHistoricalData(getIt<CurrencyRepository>()));

  // BLoCs
  getIt.registerFactory(
    () => CurrencyListBloc(getCurrencies: getIt<GetCurrencies>()),
  );
  getIt.registerFactory(
    () => CurrencyConverterBloc(convertCurrency: getIt<domain.ConvertCurrency>()),
  );
  getIt.registerFactory(
    () => HistoricalDataBloc(getHistoricalData: getIt<GetHistoricalData>()),
  );
}

