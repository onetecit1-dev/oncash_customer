// To parse this JSON data, do
//
//     final allCategoriesResponseModel = allCategoriesResponseModelFromJson(jsonString);

import 'dart:convert';

AllCategoriesResponseModel allCategoriesResponseModelFromJson(String str) =>
    AllCategoriesResponseModel.fromJson(json.decode(str));

String allCategoriesResponseModelToJson(AllCategoriesResponseModel data) =>
    json.encode(data.toJson());

class AllCategoriesResponseModel {
  bool? success;
  List<CategoryData>? data;

  AllCategoriesResponseModel({this.success, this.data});

  AllCategoriesResponseModel copyWith({
    bool? success,
    List<CategoryData>? data,
  }) => AllCategoriesResponseModel(
    success: success ?? this.success,
    data: data ?? this.data,
  );

  factory AllCategoriesResponseModel.fromJson(Map<String, dynamic> json) =>
      AllCategoriesResponseModel(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<CategoryData>.from(
                json["data"]!.map((x) => CategoryData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class CategoryData {
  int? id;
  String? sefUrl;
  String? title;
  String? image;
  String? appImage;
  String? status;
  String? hoverImage;

  CategoryData({
    this.id,
    this.sefUrl,
    this.title,
    this.image,
    this.status,
    this.hoverImage,
    this.appImage,
  });

  CategoryData copyWith({
    int? id,
    String? sefUrl,
    String? title,
    String? image,
    String? status,
    String? hoverImage,
    String? appImage,
  }) => CategoryData(
    id: id ?? this.id,
    sefUrl: sefUrl ?? this.sefUrl,
    title: title ?? this.title,
    image: image ?? this.image,
    appImage: image ?? this.appImage,
    status: status ?? this.status,
    hoverImage: hoverImage ?? this.hoverImage,
  );

  factory CategoryData.fromJson(Map<String, dynamic> json) => CategoryData(
    id: json["id"],
    sefUrl: json["sef_url"],
    title: json["title"],
    image: json["image"],
    appImage: json["app_image"],
    status: json["status"],
    hoverImage: json["hover_image"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "sef_url": sefUrl,
    "title": title,
    "image": image,
    "status": status,
    "hover_image": hoverImage,
    "app_image": appImage,
  };
}
