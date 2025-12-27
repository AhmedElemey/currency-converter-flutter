import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/injection/injection.dart';
import 'features/currency/presentation/bloc/currency_converter/currency_converter_bloc.dart';
import 'features/currency/presentation/bloc/currency_list/currency_list_bloc.dart';
import 'features/currency/presentation/bloc/currency_list/currency_list_event.dart';
import 'features/currency/presentation/bloc/historical_data/historical_data_bloc.dart';
import 'features/currency/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Currency Converter App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<CurrencyListBloc>(
            create: (context) => getIt<CurrencyListBloc>()..add(LoadCurrencies()),
          ),
          BlocProvider<CurrencyConverterBloc>(
            create: (context) => getIt<CurrencyConverterBloc>(),
          ),
          BlocProvider<HistoricalDataBloc>(
            create: (context) => getIt<HistoricalDataBloc>(),
          ),
        ],
        child: const HomePage(),
      ),
    );
  }
}
