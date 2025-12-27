// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'historical_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HistoricalDataModel _$HistoricalDataModelFromJson(Map<String, dynamic> json) =>
    HistoricalDataModel(
      currencyPair: json['currencyPair'] as String,
      date: DateTime.parse(json['date'] as String),
      rate: (json['rate'] as num).toDouble(),
    );

Map<String, dynamic> _$HistoricalDataModelToJson(
  HistoricalDataModel instance,
) => <String, dynamic>{
  'currencyPair': instance.currencyPair,
  'date': instance.date.toIso8601String(),
  'rate': instance.rate,
};

