// To parse this JSON data, do
//
//     final searchResponseModel = searchResponseModelFromJson(jsonString);

import 'dart:convert';

SearchResponseModel searchResponseModelFromJson(String str) =>
    SearchResponseModel.fromJson(json.decode(str));

String searchResponseModelToJson(SearchResponseModel data) =>
    json.encode(data.toJson());

class SearchResponseModel {
  bool? success;
  List<SearchData>? data;

  SearchResponseModel({this.success, this.data});

  SearchResponseModel copyWith({bool? success, List<SearchData>? data}) =>
      SearchResponseModel(
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) =>
      SearchResponseModel(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<SearchData>.from(
                json["data"]!.map((x) => SearchData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class SearchData {
  int? id;
  String? title;
  String? sefUrl;
  String? image;
  String? catId;

  SearchData({this.id, this.title, this.sefUrl, this.image, this.catId});

  SearchData copyWith({
    int? id,
    String? title,
    String? sefUrl,
    String? image,
    String? catId,
  }) => SearchData(
    id: id ?? this.id,
    title: title ?? this.title,
    sefUrl: sefUrl ?? this.sefUrl,
    image: image ?? this.image,
    catId: catId ?? this.catId,
  );

  factory SearchData.fromJson(Map<String, dynamic> json) => SearchData(
    id: json["id"],
    title: json["title"],
    sefUrl: json["sef_url"],
    image: json["model_img"],
    catId: json["category_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "sef_url": sefUrl,
    "model_img": image,
    'category_id': catId,
  };
}
