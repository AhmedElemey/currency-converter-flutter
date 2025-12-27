import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:my_new_flutter_app/core/utils/result.dart';
import 'package:my_new_flutter_app/features/currency/domain/entities/conversion_result.dart';
import 'package:my_new_flutter_app/features/currency/domain/repositories/currency_repository.dart';
import 'package:my_new_flutter_app/features/currency/domain/usecases/convert_currency.dart';

import 'convert_currency_test.mocks.dart';

@GenerateMocks([CurrencyRepository])
void main() {
  late ConvertCurrency useCase;
  late MockCurrencyRepository mockRepository;

  setUp(() {
    mockRepository = MockCurrencyRepository();
    useCase = ConvertCurrency(mockRepository);
  });

  const tParams = ConvertCurrencyParams(
    from: 'USD',
    to: 'EUR',
    amount: 100.0,
  );

  const tConversionResult = ConversionResult(
    fromCurrency: 'USD',
    toCurrency: 'EUR',
    amount: 100.0,
    convertedAmount: 85.0,
    exchangeRate: 0.85,
  );

  test('should convert currency from the repository', () async {
    // Arrange
    when(mockRepository.convertCurrency(
      from: anyNamed('from'),
      to: anyNamed('to'),
      amount: anyNamed('amount'),
    )).thenAnswer((_) async => Success(tConversionResult));

    // Act
    final result = await useCase(tParams);

    // Assert
    expect(result, isA<Result<ConversionResult>>());
    if (result is Success<ConversionResult>) {
      expect(result.data.fromCurrency, 'USD');
      expect(result.data.toCurrency, 'EUR');
      expect(result.data.amount, 100.0);
      expect(result.data.convertedAmount, 85.0);
      expect(result.data.exchangeRate, 0.85);
    }
    verify(mockRepository.convertCurrency(
      from: 'USD',
      to: 'EUR',
      amount: 100.0,
    )).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}


