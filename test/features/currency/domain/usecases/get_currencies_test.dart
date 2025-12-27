import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:my_new_flutter_app/core/usecases/usecase.dart';
import 'package:my_new_flutter_app/core/utils/result.dart';
import 'package:my_new_flutter_app/features/currency/domain/entities/currency.dart';
import 'package:my_new_flutter_app/features/currency/domain/repositories/currency_repository.dart';
import 'package:my_new_flutter_app/features/currency/domain/usecases/get_currencies.dart';

import 'get_currencies_test.mocks.dart';

@GenerateMocks([CurrencyRepository])
void main() {
  late GetCurrencies useCase;
  late MockCurrencyRepository mockRepository;

  setUp(() {
    mockRepository = MockCurrencyRepository();
    useCase = GetCurrencies(mockRepository);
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

  test('should get currencies from the repository', () async {
    // Arrange
    when(mockRepository.getCurrencies())
        .thenAnswer((_) async => Success(tCurrencies));

    // Act
    final result = await useCase(NoParams());

    // Assert
    expect(result, isA<Result<List<Currency>>>());
    if (result is Success<List<Currency>>) {
      expect(result.data, tCurrencies);
    }
    verify(mockRepository.getCurrencies()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}

