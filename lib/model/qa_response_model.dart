// To parse this JSON data, do
//
//     final qaResponseModel = qaResponseModelFromJson(jsonString);

import 'dart:convert';

QaResponseModel qaResponseModelFromJson(String str) =>
    QaResponseModel.fromJson(json.decode(str));

String qaResponseModelToJson(QaResponseModel data) =>
    json.encode(data.toJson());

class QaResponseModel {
  bool? success;
  List<QaData>? data;

  QaResponseModel({this.success, this.data});

  factory QaResponseModel.fromJson(Map<String, dynamic> json) =>
      QaResponseModel(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<QaData>.from(json["data"]!.map((x) => QaData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class QaData {
  int? id;
  String? name;
  String? description;

  QaData({this.id, this.name, this.description});

  factory QaData.fromJson(Map<String, dynamic> json) => QaData(
    id: json["id"],
    name: json["name"],
    description: json["description"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
  };
}
