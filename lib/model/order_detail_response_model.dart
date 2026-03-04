// To parse this JSON data, do
//
//     final orderDetailResponseModel = orderDetailResponseModelFromJson(jsonString);

import 'dart:convert';

OrderDetailResponseModel orderDetailResponseModelFromJson(String str) => OrderDetailResponseModel.fromJson(json.decode(str));

String orderDetailResponseModelToJson(OrderDetailResponseModel data) => json.encode(data.toJson());

class OrderDetailResponseModel {
  bool? success;
  int? orderId;
  String? status;
  String? paymentMethod;
  BankDetails? bankDetails;
  String? promocode;
  String? promocodeAmt;
  DateTime? shippingPickupDate;
  String? shippingPickupTime;
  Address? address;
  List<Item>? items;

  OrderDetailResponseModel({
    this.success,
    this.orderId,
    this.status,
    this.paymentMethod,
    this.bankDetails,
    this.promocode,
    this.promocodeAmt,
    this.shippingPickupDate,
    this.shippingPickupTime,
    this.address,
    this.items,
  });

  OrderDetailResponseModel copyWith({
    bool? success,
    int? orderId,
    String? status,
    String? paymentMethod,
    BankDetails? bankDetails,
    String? promocode,
    String? promocodeAmt,
    DateTime? shippingPickupDate,
    String? shippingPickupTime,
    Address? address,
    List<Item>? items,
  }) =>
      OrderDetailResponseModel(
        success: success ?? this.success,
        orderId: orderId ?? this.orderId,
        status: status ?? this.status,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        bankDetails: bankDetails ?? this.bankDetails,
        promocode: promocode ?? this.promocode,
        promocodeAmt: promocodeAmt ?? this.promocodeAmt,
        shippingPickupDate: shippingPickupDate ?? this.shippingPickupDate,
        shippingPickupTime: shippingPickupTime ?? this.shippingPickupTime,
        address: address ?? this.address,
        items: items ?? this.items,
      );

  factory OrderDetailResponseModel.fromJson(Map<String, dynamic> json) => OrderDetailResponseModel(
    success: json["success"],
    orderId: json["order_id"],
    status: json["status"],
    paymentMethod: json["payment_method"],
    bankDetails: json["bank_details"] == null ? null : BankDetails.fromJson(json["bank_details"]),
    promocode: json["promocode"],
    promocodeAmt: json["promocode_amt"],
    shippingPickupDate: json["shipping_pickup_date"] == null ? null : DateTime.parse(json["shipping_pickup_date"]),
    shippingPickupTime: json["shipping_pickup_time"],
    address: json["address"] == null ? null : Address.fromJson(json["address"]),
    items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "order_id": orderId,
    "status": status,
    "payment_method": paymentMethod,
    "bank_details": bankDetails?.toJson(),
    "promocode": promocode,
    "promocode_amt": promocodeAmt,
    "shipping_pickup_date": "${shippingPickupDate!.year.toString().padLeft(4, '0')}-${shippingPickupDate!.month.toString().padLeft(2, '0')}-${shippingPickupDate!.day.toString().padLeft(2, '0')}",
    "shipping_pickup_time": shippingPickupTime,
    "address": address?.toJson(),
    "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
  };
}

class Address {
  String? id;
  String? name;
  String? mobileNo;
  String? alternateMobNo;
  String? landmark;
  String? addressType;
  String? state;
  String? pincode;
  String? address;

  Address({
    this.id,
    this.name,
    this.mobileNo,
    this.alternateMobNo,
    this.landmark,
    this.addressType,
    this.state,
    this.pincode,
    this.address,
  });

  Address copyWith({
    String? id,
    String? name,
    String? mobileNo,
    String? alternateMobNo,
    String? landmark,
    String? addressType,
    String? state,
    String? pincode,
    String? address,
  }) =>
      Address(
        id: id ?? this.id,
        name: name ?? this.name,
        mobileNo: mobileNo ?? this.mobileNo,
        alternateMobNo: alternateMobNo ?? this.alternateMobNo,
        landmark: landmark ?? this.landmark,
        addressType: addressType ?? this.addressType,
        state: state ?? this.state,
        pincode: pincode ?? this.pincode,
        address: address ?? this.address,
      );

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json["id"],
    name: json["name"],
    mobileNo: json["mobile_no"],
    alternateMobNo: json["alternate_mob_no"],
    landmark: json["landmark"],
    addressType: json["address_type"],
    state: json["state"],
    pincode: json["pincode"],
    address: json["address"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "mobile_no": mobileNo,
    "alternate_mob_no": alternateMobNo,
    "landmark": landmark,
    "address_type": addressType,
    "state": state,
    "pincode": pincode,
    "address": address,
  };
}

class BankDetails {
  String? bankName;
  dynamic upiId;
  dynamic accountHolderName;
  dynamic accountNumber;
  dynamic ifscCode;

  BankDetails({
    this.bankName,
    this.upiId,
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
  });

  BankDetails copyWith({
    String? bankName,
    dynamic upiId,
    dynamic accountHolderName,
    dynamic accountNumber,
    dynamic ifscCode,
  }) =>
      BankDetails(
        bankName: bankName ?? this.bankName,
        upiId: upiId ?? this.upiId,
        accountHolderName: accountHolderName ?? this.accountHolderName,
        accountNumber: accountNumber ?? this.accountNumber,
        ifscCode: ifscCode ?? this.ifscCode,
      );

  factory BankDetails.fromJson(Map<String, dynamic> json) => BankDetails(
    bankName: json["bank_name"],
    upiId: json["upi_id"],
    accountHolderName: json["account_holder_name"],
    accountNumber: json["account_number"],
    ifscCode: json["ifsc_code"],
  );

  Map<String, dynamic> toJson() => {
    "bank_name": bankName,
    "upi_id": upiId,
    "account_holder_name": accountHolderName,
    "account_number": accountNumber,
    "ifsc_code": ifscCode,
  };
}

class Item {
  String? orderItemId;
  String? orderId;
  String? itemName;
  String? price;
  String? quantityPrice;
  String? quantity;
  String? capacity;
  String? orderStatus;
  String? paymentMethod;
  String? bankName;
  dynamic upiId;
  dynamic accountHolderName;
  dynamic ifscCode;
  dynamic accountNumber;
  String? promocode;
  String? promocodeAmt;
  DateTime? shippingPickupDate;
  String? shippingPickupTime;
  String? addressId;
  String? sefUrl;
  String? modelTitle;
  String? modelImg;

  Item({
    this.orderItemId,
    this.orderId,
    this.itemName,
    this.price,
    this.quantityPrice,
    this.quantity,
    this.capacity,
    this.orderStatus,
    this.paymentMethod,
    this.bankName,
    this.upiId,
    this.accountHolderName,
    this.ifscCode,
    this.accountNumber,
    this.promocode,
    this.promocodeAmt,
    this.shippingPickupDate,
    this.shippingPickupTime,
    this.addressId,
    this.sefUrl,
    this.modelTitle,
    this.modelImg,
  });

  Item copyWith({
    String? orderItemId,
    String? orderId,
    String? itemName,
    String? price,
    String? quantityPrice,
    String? quantity,
    String? capacity,
    String? orderStatus,
    String? paymentMethod,
    String? bankName,
    dynamic upiId,
    dynamic accountHolderName,
    dynamic ifscCode,
    dynamic accountNumber,
    String? promocode,
    String? promocodeAmt,
    DateTime? shippingPickupDate,
    String? shippingPickupTime,
    String? addressId,
    String? sefUrl,
    String? modelTitle,
    String? modelImg,
  }) =>
      Item(
        orderItemId: orderItemId ?? this.orderItemId,
        orderId: orderId ?? this.orderId,
        itemName: itemName ?? this.itemName,
        price: price ?? this.price,
        quantityPrice: quantityPrice ?? this.quantityPrice,
        quantity: quantity ?? this.quantity,
        capacity: capacity ?? this.capacity,
        orderStatus: orderStatus ?? this.orderStatus,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        bankName: bankName ?? this.bankName,
        upiId: upiId ?? this.upiId,
        accountHolderName: accountHolderName ?? this.accountHolderName,
        ifscCode: ifscCode ?? this.ifscCode,
        accountNumber: accountNumber ?? this.accountNumber,
        promocode: promocode ?? this.promocode,
        promocodeAmt: promocodeAmt ?? this.promocodeAmt,
        shippingPickupDate: shippingPickupDate ?? this.shippingPickupDate,
        shippingPickupTime: shippingPickupTime ?? this.shippingPickupTime,
        addressId: addressId ?? this.addressId,
        sefUrl: sefUrl ?? this.sefUrl,
        modelTitle: modelTitle ?? this.modelTitle,
        modelImg: modelImg ?? this.modelImg,
      );

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    orderItemId: json["order_item_id"],
    orderId: json["order_id"],
    itemName: json["item_name"],
    price: json["price"],
    quantityPrice: json["quantity_price"],
    quantity: json["quantity"],
    capacity: json["capacity"],
    orderStatus: json["order_status"],
    paymentMethod: json["payment_method"],
    bankName: json["bank_name"],
    upiId: json["upi_id"],
    accountHolderName: json["account_holder_name"],
    ifscCode: json["ifsc_code"],
    accountNumber: json["account_number"],
    promocode: json["promocode"],
    promocodeAmt: json["promocode_amt"],
    shippingPickupDate: json["shipping_pickup_date"] == null ? null : DateTime.parse(json["shipping_pickup_date"]),
    shippingPickupTime: json["shipping_pickup_time"],
    addressId: json["address_id"],
    sefUrl: json["sef_url"],
    modelTitle: json["model_title"],
    modelImg: json["model_img"],
  );

  Map<String, dynamic> toJson() => {
    "order_item_id": orderItemId,
    "order_id": orderId,
    "item_name": itemName,
    "price": price,
    "quantity_price": quantityPrice,
    "quantity": quantity,
    "capacity": capacity,
    "order_status": orderStatus,
    "payment_method": paymentMethod,
    "bank_name": bankName,
    "upi_id": upiId,
    "account_holder_name": accountHolderName,
    "ifsc_code": ifscCode,
    "account_number": accountNumber,
    "promocode": promocode,
    "promocode_amt": promocodeAmt,
    "shipping_pickup_date": "${shippingPickupDate!.year.toString().padLeft(4, '0')}-${shippingPickupDate!.month.toString().padLeft(2, '0')}-${shippingPickupDate!.day.toString().padLeft(2, '0')}",
    "shipping_pickup_time": shippingPickupTime,
    "address_id": addressId,
    "sef_url": sefUrl,
    "model_title": modelTitle,
    "model_img": modelImg,
  };
}
