import 'dart:convert';

AllBrandsResponseModel allBrandsResponseModelFromJson(String str) =>
    AllBrandsResponseModel.fromJson(json.decode(str));

String allBrandsResponseModelToJson(AllBrandsResponseModel data) =>
    json.encode(data.toJson());

class AllBrandsResponseModel {
  bool? success;
  List<BrandData>? data;

  AllBrandsResponseModel({this.success, this.data});

  AllBrandsResponseModel copyWith({bool? success, List<BrandData>? data}) =>
      AllBrandsResponseModel(
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory AllBrandsResponseModel.fromJson(Map<String, dynamic> json) =>
      AllBrandsResponseModel(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<BrandData>.from(
                json["data"]!.map((x) => BrandData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class BrandData {
  int? id;
  String? title;
  String? sefUrl;
  String? image;

  BrandData({this.id, this.title, this.sefUrl, this.image});

  BrandData copyWith({int? id, String? title, String? sefUrl, String? image}) =>
      BrandData(
        id: id ?? this.id,
        title: title ?? this.title,
        sefUrl: sefUrl ?? this.sefUrl,
        image: image ?? this.image,
      );

  factory BrandData.fromJson(Map<String, dynamic> json) => BrandData(
    id: json["id"],
    title: json["title"],
    sefUrl: json["sef_url"],
    image: json["image"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "sef_url": sefUrl,
    "image": image,
  };
}
