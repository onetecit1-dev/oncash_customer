// To parse this JSON data, do
//
//     final variantResponseModel = variantResponseModelFromJson(jsonString);

import 'dart:convert';

VariantResponseModel variantResponseModelFromJson(String str) =>
    VariantResponseModel.fromJson(json.decode(str));

String variantResponseModelToJson(VariantResponseModel data) =>
    json.encode(data.toJson());

class VariantResponseModel {
  bool? success;
  VariantData? data;

  VariantResponseModel({this.success, this.data});

  factory VariantResponseModel.fromJson(Map<String, dynamic> json) =>
      VariantResponseModel(
        success: json["success"],
        data: json["data"] == null ? null : VariantData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {"success": success, "data": data?.toJson()};
}

class VariantData {
  String? title;
  String? modelImg;
  String? categoryId;
  String? basePrice;
  List<CapacityVariant>? capacity;

  VariantData({
    this.title,
    this.modelImg,
    this.categoryId,
    this.basePrice,
    this.capacity,
  });

  factory VariantData.fromJson(Map<String, dynamic> json) => VariantData(
    title: json["title"],
    modelImg: json["model_img"],
    categoryId: json["category_id"],
    basePrice: json['base_price'],
    capacity: json["capacity"] == null
        ? []
        : List<CapacityVariant>.from(
            json["capacity"]!.map((x) => CapacityVariant.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "model_img": modelImg,
    "category_id": categoryId,
    'base_price': basePrice,
    "capacity": capacity == null
        ? []
        : List<dynamic>.from(capacity!.map((x) => x.toJson())),
  };
}

class CapacityVariant {
  String? label;
  int? basePrice;
  int? uptoPrice;

  CapacityVariant({this.label, this.basePrice, this.uptoPrice});

  factory CapacityVariant.fromJson(Map<String, dynamic> json) =>
      CapacityVariant(
        label: json["label"],
        basePrice: json["base_price"],
        uptoPrice: json["upto_price"],
      );

  Map<String, dynamic> toJson() => {
    "label": label,
    "base_price": basePrice,
    "upto_price": uptoPrice,
  };
}
