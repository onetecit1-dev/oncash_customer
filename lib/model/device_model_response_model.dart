// To parse this JSON data, do
//
//     final deviceModelResponseModel = deviceModelResponseModelFromJson(jsonString);

import 'dart:convert';

DeviceModelResponseModel deviceModelResponseModelFromJson(String str) =>
    DeviceModelResponseModel.fromJson(json.decode(str));

String deviceModelResponseModelToJson(DeviceModelResponseModel data) =>
    json.encode(data.toJson());

class DeviceModelResponseModel {
  bool? success;
  List<DeviceData>? data;

  DeviceModelResponseModel({this.success, this.data});

  factory DeviceModelResponseModel.fromJson(Map<String, dynamic> json) =>
      DeviceModelResponseModel(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<DeviceData>.from(
                json["data"]!.map((x) => DeviceData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class DeviceData {
  int? id;
  String? sefUrl;
  String? title;
  Brand? category;
  Brand? brand;
  Brand? modelSeries;
  int? price;
  List<Capacity>? capacity;
  String? modelImg;

  DeviceData({
    this.id,
    this.sefUrl,
    this.title,
    this.category,
    this.brand,
    this.modelSeries,
    this.price,
    this.capacity,
    this.modelImg,
  });

  factory DeviceData.fromJson(Map<String, dynamic> json) => DeviceData(
    id: json["id"],
    sefUrl: json["sef_url"],
    title: json["title"],
    category: json["category"] == null
        ? null
        : Brand.fromJson(json["category"]),
    brand: json["brand"] == null ? null : Brand.fromJson(json["brand"]),
    modelSeries: json["model_series"] == null
        ? null
        : Brand.fromJson(json["model_series"]),
    price: json["price"],
    capacity: json["capacity"] == null
        ? []
        : List<Capacity>.from(
            json["capacity"]!.map((x) => Capacity.fromJson(x)),
          ),
    modelImg: json["model_img"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "sef_url": sefUrl,
    "title": title,
    "category": category?.toJson(),
    "brand": brand?.toJson(),
    "model_series": modelSeries?.toJson(),
    "price": price,
    "capacity": capacity == null
        ? []
        : List<dynamic>.from(capacity!.map((x) => x.toJson())),
    "model_img": modelImg,
  };
}

class Brand {
  int? id;
  String? title;

  Brand({this.id, this.title});

  factory Brand.fromJson(Map<String, dynamic> json) =>
      Brand(id: json["id"], title: json["title"]);

  Map<String, dynamic> toJson() => {"id": id, "title": title};
}

class Capacity {
  String? label;
  int? basePrice;
  int? uptoPrice;

  Capacity({this.label, this.basePrice, this.uptoPrice});

  factory Capacity.fromJson(Map<String, dynamic> json) => Capacity(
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
