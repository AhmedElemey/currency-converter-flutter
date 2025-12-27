import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/currency.dart';

part 'currency_model.g.dart';

@JsonSerializable()
class CurrencyModel extends Currency {
  const CurrencyModel({
    required super.id,
    required super.currencyName,
    required super.currencySymbol,
    required super.countryCode,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) =>
      _$CurrencyModelFromJson(json);

  Map<String, dynamic> toJson() => _$CurrencyModelToJson(this);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'currencyName': currencyName,
      'currencySymbol': currencySymbol,
      'countryCode': countryCode,
    };
  }

  factory CurrencyModel.fromMap(Map<String, dynamic> map) {
    return CurrencyModel(
      id: map['id'] as String,
      currencyName: map['currencyName'] as String,
      currencySymbol: map['currencySymbol'] as String,
      countryCode: map['countryCode'] as String,
    );
  }
}


