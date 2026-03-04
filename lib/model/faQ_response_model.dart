// To parse this JSON data, do
//
//     final faQResponseModel = faQResponseModelFromJson(jsonString);

import 'dart:convert';

FaQResponseModel faQResponseModelFromJson(String str) => FaQResponseModel.fromJson(json.decode(str));

String faQResponseModelToJson(FaQResponseModel data) => json.encode(data.toJson());

class FaQResponseModel {
  bool? success;
  List<FaQData>? data;

  FaQResponseModel({
    this.success,
    this.data,
  });

  FaQResponseModel copyWith({
    bool? success,
    List<FaQData>? data,
  }) =>
      FaQResponseModel(
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory FaQResponseModel.fromJson(Map<String, dynamic> json) => FaQResponseModel(
    success: json["success"],
    data: json["data"] == null ? [] : List<FaQData>.from(json["data"]!.map((x) => FaQData.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class FaQData {
  int? id;
  String? title;
  String? description;
  int? ordering;

  FaQData({
    this.id,
    this.title,
    this.description,
    this.ordering,
  });

  FaQData copyWith({
    int? id,
    String? title,
    String? description,
    int? ordering,
  }) =>
      FaQData(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        ordering: ordering ?? this.ordering,
      );

  factory FaQData.fromJson(Map<String, dynamic> json) => FaQData(
    id: json["id"],
    title: json["title"],
    description: json["description"],
    ordering: json["ordering"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "description": description,
    "ordering": ordering,
  };
}
