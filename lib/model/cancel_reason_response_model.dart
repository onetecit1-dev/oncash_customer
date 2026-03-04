// To parse this JSON data, do
//
//     final cancelResponseModel = cancelResponseModelFromJson(jsonString);

import 'dart:convert';

CancelResponseModel cancelResponseModelFromJson(String str) => CancelResponseModel.fromJson(json.decode(str));

String cancelResponseModelToJson(CancelResponseModel data) => json.encode(data.toJson());

class CancelResponseModel {
  bool? success;
  List<Datum>? data;

  CancelResponseModel({
    this.success,
    this.data,
  });

  CancelResponseModel copyWith({
    bool? success,
    List<Datum>? data,
  }) =>
      CancelResponseModel(
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory CancelResponseModel.fromJson(Map<String, dynamic> json) => CancelResponseModel(
    success: json["success"],
    data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class Datum {
  String? id;
  String? reason;

  Datum({
    this.id,
    this.reason,
  });

  Datum copyWith({
    String? id,
    String? reason,
  }) =>
      Datum(
        id: id ?? this.id,
        reason: reason ?? this.reason,
      );

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    reason: json["reason"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "reason": reason,
  };
}
