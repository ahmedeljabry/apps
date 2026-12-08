import 'dart:convert';

import 'package:stackfood_multivendor_driver/api/api_client.dart';
import 'package:stackfood_multivendor_driver/feature/notification/domain/models/notification_model.dart';
import 'package:stackfood_multivendor_driver/feature/notification/domain/repositories/notification_repository_interface.dart';
import 'package:stackfood_multivendor_driver/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationRepository implements NotificationRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  NotificationRepository({
    required this.apiClient,
    required this.sharedPreferences,
  });

  @override
  Future<List<NotificationModel>?> getList() async {
    final List<NotificationModel> notificationList = [];
    Response response = await apiClient.getData(
      '${AppConstants.notificationUri}${_getUserToken()}',
    );
    if (response.statusCode == 200 && response.body is List) {
      for (final dynamic item in response.body) {
        if (item is! Map) continue;
        final notify = Map<String, dynamic>.from(item);
        final notification = NotificationModel.fromJson(notify);
        final data = notify['data'];
        if (data is Map) {
          notification.title ??= data['title']?.toString();
          notification.description ??= data['description']?.toString();
        }
        notification.imageFullUrl = notify['image_full_url']?.toString();
        notificationList.add(notification);
      }
    }
    return notificationList;
  }

  @override
  Future<bool> sendDeliveredNotification(int? orderID) async {
    Response response = await apiClient.postData(
      AppConstants.deliveredOrderNotificationUri,
      {"_method": "put", 'token': _getUserToken(), 'order_id': orderID},
    );
    return (response.statusCode == 200);
  }

  @override
  void saveSeenNotificationCount(int count) {
    sharedPreferences.setInt(AppConstants.notificationCount, count);
  }

  @override
  int? getSeenNotificationCount() {
    return sharedPreferences.getInt(AppConstants.notificationCount);
  }

  String _getUserToken() {
    return sharedPreferences.getString(AppConstants.token) ?? "";
  }

  @override
  List<int> getNotificationIdList() {
    List<String>? list = [];
    if (sharedPreferences.containsKey(AppConstants.notificationIdList)) {
      list = sharedPreferences.getStringList(AppConstants.notificationIdList);
    }
    List<int> notificationIdList = [];
    for (var id in list!) {
      notificationIdList.add(jsonDecode(id));
    }
    return notificationIdList;
  }

  @override
  void addSeenNotificationIdList(List<int> notificationList) {
    List<String> list = [];
    for (int id in notificationList) {
      list.add(jsonEncode(id));
    }
    sharedPreferences.setStringList(AppConstants.notificationIdList, list);
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int id) {
    throw UnimplementedError();
  }

  @override
  Future get(int id) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body) {
    throw UnimplementedError();
  }
}
