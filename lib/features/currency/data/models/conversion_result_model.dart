import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/conversion_result.dart';

part 'conversion_result_model.g.dart';

@JsonSerializable()
class ConversionResultModel extends ConversionResult {
  const ConversionResultModel({
    required super.fromCurrency,
    required super.toCurrency,
    required super.amount,
    required super.convertedAmount,
    required super.exchangeRate,
  });

  factory ConversionResultModel.fromJson(Map<String, dynamic> json) =>
      _$ConversionResultModelFromJson(json);
}


