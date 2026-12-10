// To parse this JSON data, do
//
//     final notificationResponseModel = notificationResponseModelFromJson(jsonString);

import 'dart:convert';

NotificationResponseModel notificationResponseModelFromJson(String str) =>
    NotificationResponseModel.fromJson(json.decode(str));

String notificationResponseModelToJson(NotificationResponseModel data) =>
    json.encode(data.toJson());

class NotificationResponseModel {
  bool? success;
  int? count;
  List<NotificationData>? data;

  NotificationResponseModel({this.success, this.count, this.data});

  NotificationResponseModel copyWith({
    bool? success,
    int? count,
    List<NotificationData>? data,
  }) => NotificationResponseModel(
    success: success ?? this.success,
    count: count ?? this.count,
    data: data ?? this.data,
  );

  factory NotificationResponseModel.fromJson(Map<String, dynamic> json) =>
      NotificationResponseModel(
        success: json["success"],
        count: json["count"],
        data: json["data"] == null
            ? []
            : List<NotificationData>.from(
                json["data"]!.map((x) => NotificationData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "count": count,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class NotificationData {
  int? id;
  String? msgHeader;
  String? msgBody;
  String? status;
  String? createdAt;

  NotificationData({
    this.id,
    this.msgHeader,
    this.msgBody,
    this.status,
    this.createdAt,
  });

  NotificationData copyWith({
    int? id,
    String? msgHeader,
    String? msgBody,
    String? status,
    String? createdAt,
  }) => NotificationData(
    id: id ?? this.id,
    msgHeader: msgHeader ?? this.msgHeader,
    msgBody: msgBody ?? this.msgBody,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );

  factory NotificationData.fromJson(Map<String, dynamic> json) =>
      NotificationData(
        id: json["id"],
        msgHeader: json["msg_header"],
        msgBody: json["msg_body"],
        status: json["status"],
        createdAt: json["created_at"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "msg_header": msgHeader,
    "msg_body": msgBody,
    "status": status,
    "created_at": createdAt,
  };
}
