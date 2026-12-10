// To parse this JSON data, do
//
//     final summaryResponseModel = summaryResponseModelFromJson(jsonString);

import 'dart:convert';

SummaryResponseModel summaryResponseModelFromJson(String str) =>
    SummaryResponseModel.fromJson(json.decode(str));

String summaryResponseModelToJson(SummaryResponseModel data) =>
    json.encode(data.toJson());

class SummaryResponseModel {
  bool? success;
  SummaryData? data;

  SummaryResponseModel({this.success, this.data});

  SummaryResponseModel copyWith({bool? success, SummaryData? data}) =>
      SummaryResponseModel(
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory SummaryResponseModel.fromJson(Map<String, dynamic> json) =>
      SummaryResponseModel(
        success: json["success"],
        data: json["data"] == null ? null : SummaryData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {"success": success, "data": data?.toJson()};
}

class SummaryData {
  int? basePrice;
  int? modelId;
  int? finalPrice;
  StepDetails? step3Details;
  StepDetails? step4Details;
  List<QaDetail>? qaDetails;
  List<dynamic>? noQuestionDetails;
  List<YesQuestionDetail>? yesQuestionDetails;
  ProcessedAnswers? processedAnswers;
  String? fieldAnswersStructure;
  int? fieldAnswersFlatCount;
  List<int>? fieldAnswersGroups;

  SummaryData({
    this.basePrice,
    this.modelId,

    this.finalPrice,
    this.step3Details,
    this.step4Details,
    this.qaDetails,
    this.noQuestionDetails,
    this.yesQuestionDetails,
    this.processedAnswers,
    this.fieldAnswersStructure,
    this.fieldAnswersFlatCount,
    this.fieldAnswersGroups,
  });

  SummaryData copyWith({
    int? basePrice,
    int? modelId,
    int? deductedAmountFirst,
    double? deductedAmountTwo,
    int? finalPrice,
    StepDetails? step3Details,
    StepDetails? step4Details,
    List<QaDetail>? qaDetails,
    List<dynamic>? noQuestionDetails,
    List<YesQuestionDetail>? yesQuestionDetails,
    ProcessedAnswers? processedAnswers,
    String? fieldAnswersStructure,
    int? fieldAnswersFlatCount,
    List<int>? fieldAnswersGroups,
  }) => SummaryData(
    basePrice: basePrice ?? this.basePrice,
    modelId: modelId ?? this.modelId,
    finalPrice: finalPrice ?? this.finalPrice,
    step3Details: step3Details ?? this.step3Details,
    step4Details: step4Details ?? this.step4Details,
    qaDetails: qaDetails ?? this.qaDetails,
    noQuestionDetails: noQuestionDetails ?? this.noQuestionDetails,
    yesQuestionDetails: yesQuestionDetails ?? this.yesQuestionDetails,
    processedAnswers: processedAnswers ?? this.processedAnswers,
    fieldAnswersStructure: fieldAnswersStructure ?? this.fieldAnswersStructure,
    fieldAnswersFlatCount: fieldAnswersFlatCount ?? this.fieldAnswersFlatCount,
    fieldAnswersGroups: fieldAnswersGroups ?? this.fieldAnswersGroups,
  );

  factory SummaryData.fromJson(Map<String, dynamic> json) => SummaryData(
    basePrice: json["base_price"],
    modelId: json["model_id"],
    finalPrice: json["final_price"],
    step3Details: json["step3_details"] == null
        ? null
        : StepDetails.fromJson(json["step3_details"]),
    step4Details: json["step4_details"] == null
        ? null
        : StepDetails.fromJson(json["step4_details"]),
    qaDetails: json["qa_details"] == null
        ? []
        : List<QaDetail>.from(
            json["qa_details"]!.map((x) => QaDetail.fromJson(x)),
          ),
    noQuestionDetails: json["no_question_details"] == null
        ? []
        : List<dynamic>.from(json["no_question_details"]!.map((x) => x)),
    yesQuestionDetails: json["yes_question_details"] == null
        ? []
        : List<YesQuestionDetail>.from(
            json["yes_question_details"]!.map(
              (x) => YesQuestionDetail.fromJson(x),
            ),
          ),
    processedAnswers: json["processed_answers"] == null
        ? null
        : ProcessedAnswers.fromJson(json["processed_answers"]),
    fieldAnswersStructure: json["field_answers_structure"],
    fieldAnswersFlatCount: json["field_answers_flat_count"],
    fieldAnswersGroups: json["field_answers_groups"] == null
        ? []
        : List<int>.from(json["field_answers_groups"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "base_price": basePrice,
    "model_id": modelId,
    "final_price": finalPrice,
    "step3_details": step3Details?.toJson(),
    "step4_details": step4Details?.toJson(),
    "qa_details": qaDetails == null
        ? []
        : List<dynamic>.from(qaDetails!.map((x) => x.toJson())),
    "no_question_details": noQuestionDetails == null
        ? []
        : List<dynamic>.from(noQuestionDetails!.map((x) => x)),
    "yes_question_details": yesQuestionDetails == null
        ? []
        : List<dynamic>.from(yesQuestionDetails!.map((x) => x.toJson())),
    "processed_answers": processedAnswers?.toJson(),
    "field_answers_structure": fieldAnswersStructure,
    "field_answers_flat_count": fieldAnswersFlatCount,
    "field_answers_groups": fieldAnswersGroups == null
        ? []
        : List<dynamic>.from(fieldAnswersGroups!.map((x) => x)),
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
  String? warning;

  FieldsProcessed({
    this.fieldId,
    this.hasData,
    this.selectedValuesCount,
    this.selectedValues,
    this.warning,
  });

  FieldsProcessed copyWith({
    int? fieldId,
    bool? hasData,
    int? selectedValuesCount,
    List<String>? selectedValues,
    String? warning,
  }) => FieldsProcessed(
    fieldId: fieldId ?? this.fieldId,
    hasData: hasData ?? this.hasData,
    selectedValuesCount: selectedValuesCount ?? this.selectedValuesCount,
    selectedValues: selectedValues ?? this.selectedValues,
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
        warning: json["warning"],
      );

  Map<String, dynamic> toJson() => {
    "field_id": fieldId,
    "has_data": hasData,
    "selected_values_count": selectedValuesCount,
    "selected_values": selectedValues == null
        ? []
        : List<dynamic>.from(selectedValues!.map((x) => x)),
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
