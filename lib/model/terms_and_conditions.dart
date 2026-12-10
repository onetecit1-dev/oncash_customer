// To parse this JSON data, do
//
//     final termsAndConditionsResponseModel = termsAndConditionsResponseModelFromJson(jsonString);

import 'dart:convert';

TermsAndConditionsResponseModel termsAndConditionsResponseModelFromJson(
  String str,
) => TermsAndConditionsResponseModel.fromJson(json.decode(str));

String termsAndConditionsResponseModelToJson(
  TermsAndConditionsResponseModel data,
) => json.encode(data.toJson());

class TermsAndConditionsResponseModel {
  String? status;
  Data? data;

  TermsAndConditionsResponseModel({this.status, this.data});

  TermsAndConditionsResponseModel copyWith({String? status, Data? data}) =>
      TermsAndConditionsResponseModel(
        status: status ?? this.status,
        data: data ?? this.data,
      );

  factory TermsAndConditionsResponseModel.fromJson(Map<String, dynamic> json) =>
      TermsAndConditionsResponseModel(
        status: json["status"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {"status": status, "data": data?.toJson()};
}

class Data {
  String? privacyPolicy;
  TermsAndConditions? termsAndConditions;

  Data({this.privacyPolicy, this.termsAndConditions});

  Data copyWith({
    String? privacyPolicy,
    TermsAndConditions? termsAndConditions,
  }) => Data(
    privacyPolicy: privacyPolicy ?? this.privacyPolicy,
    termsAndConditions: termsAndConditions ?? this.termsAndConditions,
  );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    privacyPolicy: json["privacy_policy"],
    termsAndConditions: json["terms_and_conditions"] == null
        ? null
        : TermsAndConditions.fromJson(json["terms_and_conditions"]),
  );

  Map<String, dynamic> toJson() => {
    "privacy_policy": privacyPolicy,
    "terms_and_conditions": termsAndConditions?.toJson(),
  };
}

class TermsAndConditions {
  String? website;
  String? effectiveDate;
  String? registeredAddress;
  String? email;
  String? services;
  List<String>? userObligations;
  List<String>? prohibitedActivities;
  String? paymentsAndTransactions;
  String? intellectualProperty;
  String? accountSuspensionTermination;
  String? limitationOfLiability;
  String? disputeResolutionGoverningLaw;
  String? contactUs;

  TermsAndConditions({
    this.website,
    this.effectiveDate,
    this.registeredAddress,
    this.email,
    this.services,
    this.userObligations,
    this.prohibitedActivities,
    this.paymentsAndTransactions,
    this.intellectualProperty,
    this.accountSuspensionTermination,
    this.limitationOfLiability,
    this.disputeResolutionGoverningLaw,
    this.contactUs,
  });

  TermsAndConditions copyWith({
    String? website,
    String? effectiveDate,
    String? registeredAddress,
    String? email,
    String? services,
    List<String>? userObligations,
    List<String>? prohibitedActivities,
    String? paymentsAndTransactions,
    String? intellectualProperty,
    String? accountSuspensionTermination,
    String? limitationOfLiability,
    String? disputeResolutionGoverningLaw,
    String? contactUs,
  }) => TermsAndConditions(
    website: website ?? this.website,
    effectiveDate: effectiveDate ?? this.effectiveDate,
    registeredAddress: registeredAddress ?? this.registeredAddress,
    email: email ?? this.email,
    services: services ?? this.services,
    userObligations: userObligations ?? this.userObligations,
    prohibitedActivities: prohibitedActivities ?? this.prohibitedActivities,
    paymentsAndTransactions:
        paymentsAndTransactions ?? this.paymentsAndTransactions,
    intellectualProperty: intellectualProperty ?? this.intellectualProperty,
    accountSuspensionTermination:
        accountSuspensionTermination ?? this.accountSuspensionTermination,
    limitationOfLiability: limitationOfLiability ?? this.limitationOfLiability,
    disputeResolutionGoverningLaw:
        disputeResolutionGoverningLaw ?? this.disputeResolutionGoverningLaw,
    contactUs: contactUs ?? this.contactUs,
  );

  factory TermsAndConditions.fromJson(Map<String, dynamic> json) =>
      TermsAndConditions(
        website: json["website"],
        effectiveDate: json["effective_date"],
        registeredAddress: json["registered_address"],
        email: json["email"],
        services: json["services"],
        userObligations: json["user_obligations"] == null
            ? []
            : List<String>.from(json["user_obligations"]!.map((x) => x)),
        prohibitedActivities: json["prohibited_activities"] == null
            ? []
            : List<String>.from(json["prohibited_activities"]!.map((x) => x)),
        paymentsAndTransactions: json["payments_and_transactions"],
        intellectualProperty: json["intellectual_property"],
        accountSuspensionTermination: json["account_suspension_termination"],
        limitationOfLiability: json["limitation_of_liability"],
        disputeResolutionGoverningLaw: json["dispute_resolution_governing_law"],
        contactUs: json["contact_us"],
      );

  Map<String, dynamic> toJson() => {
    "website": website,
    "effective_date": effectiveDate,
    "registered_address": registeredAddress,
    "email": email,
    "services": services,
    "user_obligations": userObligations == null
        ? []
        : List<dynamic>.from(userObligations!.map((x) => x)),
    "prohibited_activities": prohibitedActivities == null
        ? []
        : List<dynamic>.from(prohibitedActivities!.map((x) => x)),
    "payments_and_transactions": paymentsAndTransactions,
    "intellectual_property": intellectualProperty,
    "account_suspension_termination": accountSuspensionTermination,
    "limitation_of_liability": limitationOfLiability,
    "dispute_resolution_governing_law": disputeResolutionGoverningLaw,
    "contact_us": contactUs,
  };
}
