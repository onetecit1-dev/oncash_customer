// To parse this JSON data, do
//
//     final attributesResponseModel = attributesResponseModelFromJson(jsonString);

import 'dart:convert';

AttributesResponseModel attributesResponseModelFromJson(String str) => AttributesResponseModel.fromJson(json.decode(str));

String attributesResponseModelToJson(AttributesResponseModel data) => json.encode(data.toJson());

class AttributesResponseModel {
  final String? status;
  final List<AttributeData>? data;

  AttributesResponseModel({
    this.status,
    this.data,
  });

  AttributesResponseModel copyWith({
    String? status,
    List<AttributeData>? data,
  }) =>
      AttributesResponseModel(
        status: status ?? this.status,
        data: data ?? this.data,
      );

  factory AttributesResponseModel.fromJson(Map<String, dynamic> json) => AttributesResponseModel(
    status: json["status"],
    data: json["data"] == null ? [] : List<AttributeData>.from(json["data"]!.map((x) => AttributeData.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class AttributeData {
  final String? productFieldId;
  final String? name;
  final String? title;
  final String? inputType;
  final String? isRequired;
  final String? sortOrder;
  final String? questionNoId;
  final String? noQuestionOperator;
  final String? noQuestionType;
  final String? noQuestionValue;
  final String? groupAttributes;
  final List<Option>? options;

  AttributeData({
    this.productFieldId,
    this.name,
    this.title,
    this.inputType,
    this.isRequired,
    this.sortOrder,
    this.questionNoId,
    this.noQuestionOperator,
    this.noQuestionType,
    this.noQuestionValue,
    this.groupAttributes,
    this.options,
  });

  AttributeData copyWith({
    String? productFieldId,
    String? name,
    String? title,
    String? inputType,
    String? isRequired,
    String? sortOrder,
    String? questionNoId,
    String? noQuestionOperator,
    String? noQuestionType,
    String? noQuestionValue,
    String? groupAttributes,
    List<Option>? options,
  }) =>
      AttributeData(
        productFieldId: productFieldId ?? this.productFieldId,
        name: name ?? this.name,
        title: title ?? this.title,
        inputType: inputType ?? this.inputType,
        isRequired: isRequired ?? this.isRequired,
        sortOrder: sortOrder ?? this.sortOrder,
        questionNoId: questionNoId ?? this.questionNoId,
        noQuestionOperator: noQuestionOperator ?? this.noQuestionOperator,
        noQuestionType: noQuestionType ?? this.noQuestionType,
        noQuestionValue: noQuestionValue ?? this.noQuestionValue,
        groupAttributes: groupAttributes ?? this.groupAttributes,
        options: options ?? this.options,
      );

  factory AttributeData.fromJson(Map<String, dynamic> json) => AttributeData(
    productFieldId: json["product_field_id"],
    name: json["name"],
    title: json["title"],
    inputType: json["input_type"],
    isRequired: json["is_required"],
    sortOrder: json["sort_order"],
    questionNoId: json["question_no_id"],
    noQuestionOperator: json["no_question_operator"],
    noQuestionType: json["no_question_type"],
    noQuestionValue: json["no_question_value"],
    groupAttributes: json["group_attributes"],
    options: json["options"] == null ? [] : List<Option>.from(json["options"]!.map((x) => Option.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "product_field_id": productFieldId,
    "name": name,
    "title": title,
    "input_type": inputType,
    "is_required": isRequired,
    "sort_order": sortOrder,
    "question_no_id": questionNoId,
    "no_question_operator": noQuestionOperator,
    "no_question_type": noQuestionType,
    "no_question_value": noQuestionValue,
    "group_attributes": groupAttributes,
    "options": options == null ? [] : List<dynamic>.from(options!.map((x) => x.toJson())),
  };
}

class Option {
  final String? id;
  final String? label;
  final String? addSub;
  final String? priceType;
  final String? price;
  final String? isDefault;
  final String? forceZeroPrice;
  final String? forcePriceVal;
  final String? maximumPrice;
  final String? color;
  final String? tooltip;
  final String? icon;
  final String? iconUrl;

  Option({
    this.id,
    this.label,
    this.addSub,
    this.priceType,
    this.price,
    this.isDefault,
    this.forceZeroPrice,
    this.forcePriceVal,
    this.maximumPrice,
    this.color,
    this.tooltip,
    this.icon,
    this.iconUrl,
  });

  Option copyWith({
    String? id,
    String? label,
    String? addSub,
    String? priceType,
    String? price,
    String? isDefault,
    String? forceZeroPrice,
    String? forcePriceVal,
    String? maximumPrice,
    String? color,
    String? tooltip,
    String? icon,
    String? iconUrl,
  }) =>
      Option(
        id: id ?? this.id,
        label: label ?? this.label,
        addSub: addSub ?? this.addSub,
        priceType: priceType ?? this.priceType,
        price: price ?? this.price,
        isDefault: isDefault ?? this.isDefault,
        forceZeroPrice: forceZeroPrice ?? this.forceZeroPrice,
        forcePriceVal: forcePriceVal ?? this.forcePriceVal,
        maximumPrice: maximumPrice ?? this.maximumPrice,
        color: color ?? this.color,
        tooltip: tooltip ?? this.tooltip,
        icon: icon ?? this.icon,
        iconUrl: iconUrl ?? this.iconUrl,
      );

  factory Option.fromJson(Map<String, dynamic> json) => Option(
    id: json["id"],
    label: json["label"],
    addSub: json["add_sub"],
    priceType: json["price_type"],
    price: json["price"],
    isDefault: json["is_default"],
    forceZeroPrice: json["force_zero_price"],
    forcePriceVal: json["force_price_val"],
    maximumPrice: json["maximum_price"],
    color: json["color"],
    tooltip: json["tooltip"],
    icon: json["icon"],
    iconUrl: json["icon_url"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "label": label,
    "add_sub": addSub,
    "price_type": priceType,
    "price": price,
    "is_default": isDefault,
    "force_zero_price": forceZeroPrice,
    "force_price_val": forcePriceVal,
    "maximum_price": maximumPrice,
    "color": color,
    "tooltip": tooltip,
    "icon": icon,
    "icon_url": iconUrl,
  };
}
