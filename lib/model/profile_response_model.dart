// To parse this JSON data, do
//
//     final profileResponseModel = profileResponseModelFromJson(jsonString);

import 'dart:convert';

ProfileResponseModel profileResponseModelFromJson(String str) => ProfileResponseModel.fromJson(json.decode(str));

String profileResponseModelToJson(ProfileResponseModel data) => json.encode(data.toJson());

class ProfileResponseModel {
  bool? success;
  Data? data;

  ProfileResponseModel({
    this.success,
    this.data,
  });

  ProfileResponseModel copyWith({
    bool? success,
    Data? data,
  }) =>
      ProfileResponseModel(
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory ProfileResponseModel.fromJson(Map<String, dynamic> json) => ProfileResponseModel(
    success: json["success"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data?.toJson(),
  };
}

class Data {
  String? id;
  String? name;
  String? email;
  String? phone;
  String? otherPhone;
  String? image;
  String? imageUrl;

  Data({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.otherPhone,
    this.image,
    this.imageUrl,
  });

  Data copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? otherPhone,
    String? image,
    String? imageUrl,
  }) =>
      Data(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        otherPhone: otherPhone ?? this.otherPhone,
        image: image ?? this.image,
        imageUrl: imageUrl ?? this.imageUrl,
      );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    phone: json["phone"],
    otherPhone: json["other_phone"],
    image: json["image"],
    imageUrl: json["image_url"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "phone": phone,
    "other_phone": otherPhone,
    "image": image,
    "image_url": imageUrl,
  };
}
