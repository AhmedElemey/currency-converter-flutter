import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/historical_data.dart';

part 'historical_data_model.g.dart';

@JsonSerializable()
class HistoricalDataModel extends HistoricalData {
  const HistoricalDataModel({
    required super.currencyPair,
    required super.date,
    required super.rate,
  });

  factory HistoricalDataModel.fromJson(Map<String, dynamic> json) =>
      _$HistoricalDataModelFromJson(json);

  Map<String, dynamic> toMap() {
    return {
      'currencyPair': currencyPair,
      'date': date.toIso8601String(),
      'rate': rate,
    };
  }

  factory HistoricalDataModel.fromMap(Map<String, dynamic> map) {
    return HistoricalDataModel(
      currencyPair: map['currencyPair'] as String,
      date: DateTime.parse(map['date'] as String),
      rate: (map['rate'] as num).toDouble(),
    );
  }
}


