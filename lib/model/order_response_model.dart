// To parse this JSON data, do
//
//     final orderResponseModel = orderResponseModelFromJson(jsonString);

import 'dart:convert';

OrderResponseModel orderResponseModelFromJson(String str) =>
    OrderResponseModel.fromJson(json.decode(str));

String orderResponseModelToJson(OrderResponseModel data) =>
    json.encode(data.toJson());

class OrderResponseModel {
  bool? success;
  String? type;
  String? status;
  int? count;
  List<OrderData>? data;

  OrderResponseModel({
    this.success,
    this.type,
    this.status,
    this.count,
    this.data,
  });

  factory OrderResponseModel.fromJson(Map<String, dynamic> json) =>
      OrderResponseModel(
        success: json["success"],
        type: json["type"],
        status: json["status"],
        count: json["count"],
        data: json["data"] == null
            ? []
            : List<OrderData>.from(
                json["data"]!.map((x) => OrderData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "type": type,
    "status": status,
    "count": count,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class OrderData {
  String? orderId;
  ItemName? itemName;
  String? price;
  String? quantityPrice;
  String? status;
  String? sefUrl;
  String? title;
  String? modelImg;
  String? paymentMethod;
  String? capacity;
  String? isExist;
  String? partialOrderId;

  OrderData({
    this.orderId,
    this.itemName,
    this.price,
    this.quantityPrice,
    this.status,
    this.sefUrl,
    this.title,
    this.modelImg,
    this.paymentMethod,
    this.capacity,
    this.isExist,
    this.partialOrderId,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) => OrderData(
    orderId: json["order_id"],
    itemName: json["item_name"] == null
        ? null
        : ItemName.fromJson(json["item_name"]),
    price: json["price"],
    quantityPrice: json["quantity_price"],
    status: json["status"],
    sefUrl: json["sef_url"],
    title: json["title"],
    modelImg: json["model_img"],
    paymentMethod: json["payment_method"],
    capacity: json["capacity"],
    isExist: json["order_already_exist"],
    partialOrderId: json["partial_order_id"],
  );

  Map<String, dynamic> toJson() => {
    "order_id": orderId,
    "item_name": itemName?.toJson(),
    "price": price,
    "quantity_price": quantityPrice,
    "status": status,
    "sef_url": sefUrl,
    "title": title,
    "model_img": modelImg,
    "payment_method": paymentMethod,
    "capacity": capacity,
    "order_already_exist": isExist,
    "partial_order_id": partialOrderId,
  };
}

class ItemName {
  int? modelId;
  dynamic basePrice;
  dynamic finalPrice;
  String? firstAnswer;
  String? skipCalculationReason;

  String? capacity;

  ItemName({
    this.modelId,
    this.basePrice,
    this.finalPrice,

    this.firstAnswer,
    this.skipCalculationReason,

    this.capacity,
  });

  factory ItemName.fromJson(Map<String, dynamic> json) => ItemName(
    modelId: json["model_id"],
    basePrice: json["base_price"],
    finalPrice: json["final_price"],
    firstAnswer: json["first_answer"],
    skipCalculationReason: json["skip_calculation_reason"],
    capacity: json["capacity"],
  );

  Map<String, dynamic> toJson() => {
    "model_id": modelId,
    "base_price": basePrice,
    "final_price": finalPrice,
    "first_answer": firstAnswer,
    "skip_calculation_reason": skipCalculationReason,
    "capacity": capacity,
  };
}

class ProcessedAnswers {
  String? the11;
  String? the12;
  String? the13;
  String? the14;

  ProcessedAnswers({this.the11, this.the12, this.the13, this.the14});

  factory ProcessedAnswers.fromJson(Map<String, dynamic> json) =>
      ProcessedAnswers(
        the11: json["11"],
        the12: json["12"],
        the13: json["13"],
        the14: json["14"],
      );

  Map<String, dynamic> toJson() => {
    "11": the11,
    "12": the12,
    "13": the13,
    "14": the14,
  };
}

class QaDetail {
  int? questionId;
  String? questionName;
  String? originalAnswer;
  String? processedAnswer;

  QaDetail({
    this.questionId,
    this.questionName,
    this.originalAnswer,
    this.processedAnswer,
  });

  factory QaDetail.fromJson(Map<String, dynamic> json) => QaDetail(
    questionId: json["question_id"],
    questionName: json["question_name"],
    originalAnswer: json["original_answer"],
    processedAnswer: json["processed_answer"],
  );

  Map<String, dynamic> toJson() => {
    "question_id": questionId,
    "question_name": questionName,
    "original_answer": originalAnswer,
    "processed_answer": processedAnswer,
  };
}
