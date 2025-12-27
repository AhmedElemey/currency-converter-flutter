import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:my_new_flutter_app/core/usecases/usecase.dart';
import 'package:my_new_flutter_app/core/utils/result.dart';
import 'package:my_new_flutter_app/core/errors/failures.dart';
import 'package:my_new_flutter_app/features/currency/domain/entities/currency.dart';
import 'package:my_new_flutter_app/features/currency/domain/usecases/get_currencies.dart';
import 'package:my_new_flutter_app/features/currency/presentation/bloc/currency_list/currency_list_bloc.dart';
import 'package:my_new_flutter_app/features/currency/presentation/bloc/currency_list/currency_list_event.dart';
import 'package:my_new_flutter_app/features/currency/presentation/bloc/currency_list/currency_list_state.dart';

import 'currency_list_bloc_test.mocks.dart';

@GenerateMocks([GetCurrencies])
void main() {
  late CurrencyListBloc bloc;
  late MockGetCurrencies mockGetCurrencies;

  setUp(() {
    mockGetCurrencies = MockGetCurrencies();
    bloc = CurrencyListBloc(getCurrencies: mockGetCurrencies);
  });

  final tCurrencies = [
    const Currency(
      id: 'USD',
      currencyName: 'United States Dollar',
      currencySymbol: '\$',
      countryCode: 'us',
    ),
    const Currency(
      id: 'EUR',
      currencyName: 'Euro',
      currencySymbol: '€',
      countryCode: 'eu',
    ),
  ];

  test('initial state should be CurrencyListInitial', () {
    expect(bloc.state, isA<CurrencyListInitial>());
  });

  blocTest<CurrencyListBloc, CurrencyListState>(
    'emits [Loading, Loaded] when LoadCurrencies is successful',
    build: () {
      when(mockGetCurrencies(any))
          .thenAnswer((_) async => Success(tCurrencies));
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadCurrencies()),
    expect: () => [
      isA<CurrencyListLoading>(),
      isA<CurrencyListLoaded>(),
    ],
    verify: (_) {
      verify(mockGetCurrencies(NoParams())).called(1);
    },
  );

  blocTest<CurrencyListBloc, CurrencyListState>(
    'emits [Loading, Error] when LoadCurrencies fails',
    build: () {
      when(mockGetCurrencies(any))
          .thenAnswer((_) async => Error(ServerFailure('Server error')));
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadCurrencies()),
    expect: () => [
      isA<CurrencyListLoading>(),
      isA<CurrencyListError>(),
    ],
  );
}

