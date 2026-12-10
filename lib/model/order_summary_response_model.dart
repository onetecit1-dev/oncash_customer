// To parse this JSON data, do
//
//     final orderSummaryResponseModel = orderSummaryResponseModelFromJson(jsonString);

import 'dart:convert';

OrderSummaryResponseModel orderSummaryResponseModelFromJson(String str) =>
    OrderSummaryResponseModel.fromJson(json.decode(str));

String orderSummaryResponseModelToJson(OrderSummaryResponseModel data) =>
    json.encode(data.toJson());

class OrderSummaryResponseModel {
  bool? success;
  int? orderId;
  List<Summary>? summary;

  OrderSummaryResponseModel({this.success, this.orderId, this.summary});

  OrderSummaryResponseModel copyWith({
    bool? success,
    int? orderId,
    List<Summary>? summary,
  }) => OrderSummaryResponseModel(
    success: success ?? this.success,
    orderId: orderId ?? this.orderId,
    summary: summary ?? this.summary,
  );

  factory OrderSummaryResponseModel.fromJson(Map<String, dynamic> json) =>
      OrderSummaryResponseModel(
        success: json["success"],
        orderId: json["order_id"],
        summary: json["summary"] == null
            ? []
            : List<Summary>.from(
                json["summary"]!.map((x) => Summary.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "order_id": orderId,
    "summary": summary == null
        ? []
        : List<dynamic>.from(summary!.map((x) => x.toJson())),
  };
}

class Summary {
  int? modelId;
  ProcessedAnswers? processedAnswers;
  List<YesQuestionDetail>? yesQuestionDetails;
  List<NoQuestionDetail>? noQuestionDetails;
  List<QaDetail>? qaDetails;
  String? capacity;

  Summary({
    this.modelId,
    this.processedAnswers,
    this.yesQuestionDetails,
    this.noQuestionDetails,
    this.qaDetails,

    this.capacity,
  });

  Summary copyWith({
    int? modelId,
    ProcessedAnswers? processedAnswers,
    List<YesQuestionDetail>? yesQuestionDetails,
    List<NoQuestionDetail>? noQuestionDetails,

    String? capacity,
  }) => Summary(
    modelId: modelId ?? this.modelId,

    processedAnswers: processedAnswers ?? this.processedAnswers,
    yesQuestionDetails: yesQuestionDetails ?? this.yesQuestionDetails,
    noQuestionDetails: noQuestionDetails ?? this.noQuestionDetails,
    qaDetails: qaDetails ?? qaDetails,

    capacity: capacity ?? this.capacity,
  );

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
    modelId: json["model_id"],

    processedAnswers: json["processed_answers"] == null
        ? null
        : ProcessedAnswers.fromJson(json["processed_answers"]),
    yesQuestionDetails: json["yes_question_details"] == null
        ? []
        : List<YesQuestionDetail>.from(
            json["yes_question_details"]!.map(
              (x) => YesQuestionDetail.fromJson(x),
            ),
          ),
    noQuestionDetails: json["no_question_details"] == null
        ? []
        : List<NoQuestionDetail>.from(
            json["no_question_details"]!.map(
              (x) => NoQuestionDetail.fromJson(x),
            ),
          ),
    qaDetails: json["qa_details"] == null
        ? []
        : List<QaDetail>.from(
            json["qa_details"]!.map((x) => QaDetail.fromJson(x)),
          ),
    capacity: json["capacity"],
  );

  Map<String, dynamic> toJson() => {
    "model_id": modelId,
    "processed_answers": processedAnswers?.toJson(),
    "yes_question_details": yesQuestionDetails == null
        ? []
        : List<dynamic>.from(yesQuestionDetails!.map((x) => x.toJson())),
    "no_question_details": noQuestionDetails == null
        ? []
        : List<dynamic>.from(noQuestionDetails!.map((x) => x.toJson())),
    "qa_details": qaDetails == null
        ? []
        : List<dynamic>.from(qaDetails!.map((x) => x.toJson())),
    "capacity": capacity,
  };
}

class NoQuestionDetail {
  int? questionId;
  String? questionName;
  String? noQuestionDetailOperator;
  String? type;
  int? value;
  int? basePrice;
  double? calculatedAmount;
  String? appliedAs;

  NoQuestionDetail({
    this.questionId,
    this.questionName,
    this.noQuestionDetailOperator,
    this.type,
    this.value,
    this.basePrice,
    this.calculatedAmount,
    this.appliedAs,
  });

  NoQuestionDetail copyWith({
    int? questionId,
    String? questionName,
    String? noQuestionDetailOperator,
    String? type,
    int? value,
    int? basePrice,
    double? calculatedAmount,
    String? appliedAs,
  }) => NoQuestionDetail(
    questionId: questionId ?? this.questionId,
    questionName: questionName ?? this.questionName,
    noQuestionDetailOperator:
        noQuestionDetailOperator ?? this.noQuestionDetailOperator,
    type: type ?? this.type,
    value: value ?? this.value,
    basePrice: basePrice ?? this.basePrice,
    calculatedAmount: calculatedAmount ?? this.calculatedAmount,
    appliedAs: appliedAs ?? this.appliedAs,
  );

  factory NoQuestionDetail.fromJson(Map<String, dynamic> json) =>
      NoQuestionDetail(
        questionId: json["question_id"],
        questionName: json["question_name"],
        noQuestionDetailOperator: json["operator"],
        type: json["type"],
        value: json["value"],
        basePrice: json["base_price"],
        calculatedAmount: json["calculated_amount"]?.toDouble(),
        appliedAs: json["applied_as"],
      );

  Map<String, dynamic> toJson() => {
    "question_id": questionId,
    "question_name": questionName,
    "operator": noQuestionDetailOperator,
    "type": type,
    "value": value,
    "base_price": basePrice,
    "calculated_amount": calculatedAmount,
    "applied_as": appliedAs,
  };
}

class ProcessedAnswers {
  String? the11;
  String? the12;
  String? the13;
  String? the14;

  ProcessedAnswers({this.the11, this.the12, this.the13, this.the14});

  ProcessedAnswers copyWith({
    String? the11,
    String? the12,
    String? the13,
    String? the14,
  }) => ProcessedAnswers(
    the11: the11 ?? this.the11,
    the12: the12 ?? this.the12,
    the13: the13 ?? this.the13,
    the14: the14 ?? this.the14,
  );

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

  QaDetail copyWith({
    int? questionId,
    String? questionName,
    String? originalAnswer,
    String? processedAnswer,
  }) => QaDetail(
    questionId: questionId ?? this.questionId,
    questionName: questionName ?? this.questionName,
    originalAnswer: originalAnswer ?? this.originalAnswer,
    processedAnswer: processedAnswer ?? this.processedAnswer,
  );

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

class StepDetails {
  double? additionAmount;
  double? subAmount;

  StepDetails({this.additionAmount, this.subAmount});

  StepDetails copyWith({double? additionAmount, double? subAmount}) =>
      StepDetails(
        additionAmount: additionAmount ?? this.additionAmount,
        subAmount: subAmount ?? this.subAmount,
      );

  factory StepDetails.fromJson(Map<String, dynamic> json) => StepDetails(
    additionAmount: json["addition_amount"]?.toDouble(),
    subAmount: json["sub_amount"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "addition_amount": additionAmount,
    "sub_amount": subAmount,
  };
}

class YesQuestionDetail {
  int? questionId;
  String? questionName;
  List<SelectedOption>? selectedOptions;
  List<FieldsProcessed>? fieldsProcessed;

  YesQuestionDetail({
    this.questionId,
    this.questionName,
    this.selectedOptions,
    this.fieldsProcessed,
  });

  YesQuestionDetail copyWith({
    int? questionId,
    String? questionName,
    List<SelectedOption>? selectedOptions,
    List<FieldsProcessed>? fieldsProcessed,
  }) => YesQuestionDetail(
    questionId: questionId ?? this.questionId,
    questionName: questionName ?? this.questionName,
    selectedOptions: selectedOptions ?? this.selectedOptions,
    fieldsProcessed: fieldsProcessed ?? this.fieldsProcessed,
  );

  factory YesQuestionDetail.fromJson(
    Map<String, dynamic> json,
  ) => YesQuestionDetail(
    questionId: json["question_id"],
    questionName: json["question_name"],
    selectedOptions: json["selected_options"] == null
        ? []
        : List<SelectedOption>.from(
            json["selected_options"]!.map((x) => SelectedOption.fromJson(x)),
          ),
    fieldsProcessed: json["fields_processed"] == null
        ? []
        : List<FieldsProcessed>.from(
            json["fields_processed"]!.map((x) => FieldsProcessed.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "question_id": questionId,
    "question_name": questionName,
    "selected_options": selectedOptions == null
        ? []
        : List<dynamic>.from(selectedOptions!.map((x) => x.toJson())),
    "fields_processed": fieldsProcessed == null
        ? []
        : List<dynamic>.from(fieldsProcessed!.map((x) => x.toJson())),
  };
}

class FieldsProcessed {
  int? fieldId;
  bool? hasData;
  int? selectedValuesCount;
  List<String>? selectedValues;
  List<String>? warranty;
  String? warning;

  FieldsProcessed({
    this.fieldId,
    this.hasData,
    this.selectedValuesCount,
    this.selectedValues,
    this.warranty,
    this.warning,
  });

  FieldsProcessed copyWith({
    int? fieldId,
    bool? hasData,
    int? selectedValuesCount,
    List<String>? selectedValues,
    List<String>? warranty,
    String? warning,
  }) => FieldsProcessed(
    fieldId: fieldId ?? this.fieldId,
    hasData: hasData ?? this.hasData,
    selectedValuesCount: selectedValuesCount ?? this.selectedValuesCount,
    selectedValues: selectedValues ?? this.selectedValues,
    warranty: warranty ?? this.warranty,
    warning: warning ?? this.warning,
  );

  factory FieldsProcessed.fromJson(Map<String, dynamic> json) =>
      FieldsProcessed(
        fieldId: json["field_id"],
        hasData: json["has_data"],
        selectedValuesCount: json["selected_values_count"],
        selectedValues: json["selected_values"] == null
            ? []
            : List<String>.from(json["selected_values"]!.map((x) => x)),
        warranty: json["warranty"] == null
            ? []
            : List<String>.from(json["warranty"]!.map((x) => x)),
        warning: json["warning"],
      );

  Map<String, dynamic> toJson() => {
    "field_id": fieldId,
    "has_data": hasData,
    "selected_values_count": selectedValuesCount,
    "selected_values": selectedValues == null
        ? []
        : List<dynamic>.from(selectedValues!.map((x) => x)),
    "warranty": warranty == null
        ? []
        : List<dynamic>.from(warranty!.map((x) => x)),
    "warning": warning,
  };
}

class SelectedOption {
  int? fieldId;
  int? optionId;
  String? label;
  int? priceType;
  double? price;
  String? addSub;
  double? calculatedAmount;

  SelectedOption({
    this.fieldId,
    this.optionId,
    this.label,
    this.priceType,
    this.price,
    this.addSub,
    this.calculatedAmount,
  });

  SelectedOption copyWith({
    int? fieldId,
    int? optionId,
    String? label,
    int? priceType,
    double? price,
    String? addSub,
    double? calculatedAmount,
  }) => SelectedOption(
    fieldId: fieldId ?? this.fieldId,
    optionId: optionId ?? this.optionId,
    label: label ?? this.label,
    priceType: priceType ?? this.priceType,
    price: price ?? this.price,
    addSub: addSub ?? this.addSub,
    calculatedAmount: calculatedAmount ?? this.calculatedAmount,
  );

  factory SelectedOption.fromJson(Map<String, dynamic> json) => SelectedOption(
    fieldId: json["field_id"],
    optionId: json["option_id"],
    label: json["label"],
    priceType: json["price_type"],
    price: json["price"]?.toDouble(),
    addSub: json["add_sub"],
    calculatedAmount: json["calculated_amount"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "field_id": fieldId,
    "option_id": optionId,
    "label": label,
    "price_type": priceType,
    "price": price,
    "add_sub": addSub,
    "calculated_amount": calculatedAmount,
  };
}
