import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:my_new_flutter_app/features/currency/data/datasources/currency_remote_data_source.dart';
import 'package:my_new_flutter_app/core/errors/failures.dart';

import 'currency_remote_data_source_test.mocks.dart';

@GenerateMocks([Dio])
void main() {
  late CurrencyRemoteDataSourceImpl dataSource;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    dataSource = CurrencyRemoteDataSourceImpl(mockDio);
  });

  group('getCurrencies', () {
    test('should return list of currencies when API call is successful', () async {
      // Arrange
      final responseData = {
        'results': {
          'USD': {
            'currencyName': 'United States Dollar',
            'currencySymbol': '\$',
          },
          'EUR': {
            'currencyName': 'Euro',
            'currencySymbol': '€',
          },
        }
      };

      when(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .thenAnswer((_) async => Response(
                data: responseData,
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));

      // Act
      final result = await dataSource.getCurrencies();

      // Assert
      expect(result, isA<List>());
      expect(result.length, 2);
      expect(result[0].id, 'USD');
      expect(result[1].id, 'EUR');
      verify(mockDio.get(any)).called(1);
    });

    test('should throw ServerFailure when API call fails', () async {
      // Arrange
      when(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .thenAnswer((_) async => Response(
                data: {},
                statusCode: 404,
                requestOptions: RequestOptions(path: ''),
              ));

      // Act & Assert
      expect(
        () => dataSource.getCurrencies(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('should throw NetworkFailure when DioException occurs', () async {
      // Arrange
      when(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .thenThrow(DioException(
        requestOptions: RequestOptions(path: ''),
        error: 'Network error',
      ));

      // Act & Assert
      expect(
        () => dataSource.getCurrencies(),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('convertCurrency', () {
    test('should return ConversionResult when API call is successful', () async {
      // Arrange
      final responseData = {
        'USD_EUR': 0.85,
      };

      when(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .thenAnswer((_) async => Response(
                data: responseData,
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));

      // Act
      final result = await dataSource.convertCurrency(
        from: 'USD',
        to: 'EUR',
        amount: 100.0,
      );

      // Assert
      expect(result.fromCurrency, 'USD');
      expect(result.toCurrency, 'EUR');
      expect(result.amount, 100.0);
      expect(result.exchangeRate, 0.85);
      expect(result.convertedAmount, 85.0);
      verify(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .called(1);
    });

    test('should throw ServerFailure when API call fails', () async {
      // Arrange
      when(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .thenAnswer((_) async => Response(
                data: {},
                statusCode: 404,
                requestOptions: RequestOptions(path: ''),
              ));

      // Act & Assert
      expect(
        () => dataSource.convertCurrency(
          from: 'USD',
          to: 'EUR',
          amount: 100.0,
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}


