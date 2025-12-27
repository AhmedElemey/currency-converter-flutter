// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversion_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversionResultModel _$ConversionResultModelFromJson(
  Map<String, dynamic> json,
) => ConversionResultModel(
  fromCurrency: json['fromCurrency'] as String,
  toCurrency: json['toCurrency'] as String,
  amount: (json['amount'] as num).toDouble(),
  convertedAmount: (json['convertedAmount'] as num).toDouble(),
  exchangeRate: (json['exchangeRate'] as num).toDouble(),
);

Map<String, dynamic> _$ConversionResultModelToJson(
  ConversionResultModel instance,
) => <String, dynamic>{
  'fromCurrency': instance.fromCurrency,
  'toCurrency': instance.toCurrency,
  'amount': instance.amount,
  'convertedAmount': instance.convertedAmount,
  'exchangeRate': instance.exchangeRate,
};

