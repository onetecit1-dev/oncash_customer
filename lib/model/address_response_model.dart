// To parse this JSON data, do
//
//     final addressResponseModel = addressResponseModelFromJson(jsonString);

import 'dart:convert';

AddressResponseModel addressResponseModelFromJson(String str) =>
    AddressResponseModel.fromJson(json.decode(str));

String addressResponseModelToJson(AddressResponseModel data) =>
    json.encode(data.toJson());

class AddressResponseModel {
  bool? success;
  String? message;
  List<AddressData>? data;

  AddressResponseModel({this.success, this.message, this.data});

  AddressResponseModel copyWith({
    bool? success,
    String? message,
    List<AddressData>? data,
  }) => AddressResponseModel(
    success: success ?? this.success,
    message: message ?? this.message,
    data: data ?? this.data,
  );

  factory AddressResponseModel.fromJson(Map<String, dynamic> json) =>
      AddressResponseModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<AddressData>.from(
                json["data"]!.map((x) => AddressData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class AddressData {
  String? id;
  String? addressType;
  String? name;
  String? mobileNo;
  String? alternateMobNo;
  String? address;
  String? landmark;
  String? state;
  String? pincode;
  String? createdAt;
  String? isDefault;

  AddressData({
    this.id,
    this.addressType,
    this.name,
    this.mobileNo,
    this.alternateMobNo,
    this.address,
    this.landmark,
    this.state,
    this.pincode,
    this.createdAt,
    this.isDefault,
  });

  AddressData copyWith({
    String? id,
    String? addressType,
    String? name,
    String? mobileNo,
    String? alternateMobNo,
    String? address,
    String? landmark,
    String? state,
    String? pincode,
    String? createdAt,
    String? isDefault,
  }) => AddressData(
    id: id ?? this.id,
    addressType: addressType ?? this.addressType,
    name: name ?? this.name,
    mobileNo: mobileNo ?? this.mobileNo,
    alternateMobNo: alternateMobNo ?? this.alternateMobNo,
    address: address ?? this.address,
    landmark: landmark ?? this.landmark,
    state: state ?? this.state,
    pincode: pincode ?? this.pincode,
    createdAt: createdAt ?? this.createdAt,
    isDefault: isDefault ?? this.isDefault,
  );

  factory AddressData.fromJson(Map<String, dynamic> json) => AddressData(
    id: json["id"],
    addressType: json["address_type"],
    name: json["name"],
    mobileNo: json["mobile_no"],
    alternateMobNo: json["alternate_mob_no"],
    address: json["address"],
    landmark: json["landmark"],
    state: json["state"],
    pincode: json["pincode"],
    createdAt: json["created_at"],
    isDefault: json["is_default"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "address_type": addressType,
    "name": name,
    "mobile_no": mobileNo,
    "alternate_mob_no": alternateMobNo,
    "address": address,
    "landmark": landmark,
    "state": state,
    "pincode": pincode,
    "created_at": createdAt,
    'is_default': isDefault,
  };
}

PaymentResponseModel paymentResponseModelFromJson(String str) =>
    PaymentResponseModel.fromJson(json.decode(str));

String paymentResponseModelToJson(PaymentResponseModel data) =>
    json.encode(data.toJson());

class PaymentResponseModel {
  bool? success;
  String? message;
  List<PaymentData>? data;

  PaymentResponseModel({this.success, this.message, this.data});

  PaymentResponseModel copyWith({
    bool? success,
    String? message,
    List<PaymentData>? data,
  }) => PaymentResponseModel(
    success: success ?? this.success,
    message: message ?? this.message,
    data: data ?? this.data,
  );

  factory PaymentResponseModel.fromJson(Map<String, dynamic> json) =>
      PaymentResponseModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<PaymentData>.from(
                json["data"]!.map((x) => PaymentData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class PaymentData {
  String? id;
  String? paymentType;
  dynamic upiId;
  dynamic accHolderName;
  dynamic bankName;
  dynamic accNo;
  dynamic ifscCode;
  String? isDefault;
  String? createdAt;

  PaymentData({
    this.id,
    this.paymentType,
    this.upiId,
    this.accHolderName,
    this.bankName,
    this.accNo,
    this.ifscCode,
    this.isDefault,
    this.createdAt,
  });

  PaymentData copyWith({
    String? id,
    String? paymentType,
    dynamic upiId,
    dynamic accHolderName,
    dynamic bankName,
    dynamic accNo,
    dynamic ifscCode,
    String? isDefault,
    String? createdAt,
  }) => PaymentData(
    id: id ?? this.id,
    paymentType: paymentType ?? this.paymentType,
    upiId: upiId ?? this.upiId,
    accHolderName: accHolderName ?? this.accHolderName,
    bankName: bankName ?? this.bankName,
    accNo: accNo ?? this.accNo,
    ifscCode: ifscCode ?? this.ifscCode,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
  );

  factory PaymentData.fromJson(Map<String, dynamic> json) => PaymentData(
    id: json["id"],
    paymentType: json["payment_type"],
    upiId: json["upi_id"],
    accHolderName: json["acc_holder_name"],
    bankName: json["bank_name"],
    accNo: json["acc_no"],
    ifscCode: json["ifsc_code"],
    isDefault: json["is_default"],
    createdAt: json["created_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "payment_type": paymentType,
    "upi_id": upiId,
    "acc_holder_name": accHolderName,
    "bank_name": bankName,
    "acc_no": accNo,
    "ifsc_code": ifscCode,
    "is_default": isDefault,
    "created_at": createdAt,
  };
}
