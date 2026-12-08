import 'package:stackfood_multivendor_driver/feature/notification/domain/services/notification_service_interface.dart';
import 'package:stackfood_multivendor_driver/feature/notification/domain/models/notification_model.dart';
import 'package:stackfood_multivendor_driver/helper/date_converter_helper.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController implements GetxService {
  final NotificationServiceInterface notificationServiceInterface;
  NotificationController({required this.notificationServiceInterface});

  List<NotificationModel>? _notificationList;
  List<NotificationModel>? get notificationList => _notificationList;

  bool _hideNotificationButton = false;
  bool get hideNotificationButton => _hideNotificationButton;

  Future<void> getNotificationList() async {
    _notificationList = null;
    update();
    try {
      final notificationList = await notificationServiceInterface
          .getNotificationList();
      _notificationList = List<NotificationModel>.from(
        notificationList ?? <NotificationModel>[],
      );
      _notificationList!.sort((a, b) {
        final aDate = a.updatedAt ?? a.createdAt;
        final bDate = b.updatedAt ?? b.createdAt;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return DateConverter.dateTimeStringToDate(
          bDate,
        ).compareTo(DateConverter.dateTimeStringToDate(aDate));
      });
    } catch (_) {
      // Never leave the notification screen in an endless loading state when
      // the backend returns malformed or temporarily unavailable data.
      _notificationList = <NotificationModel>[];
    }
    update();
  }

  Future<bool> sendDeliveredNotification(int? orderID) async {
    _hideNotificationButton = true;
    update();
    bool success = await notificationServiceInterface.sendDeliveredNotification(
      orderID,
    );
    bool isSuccess;
    success ? isSuccess = true : isSuccess = false;
    _hideNotificationButton = false;
    update();
    return isSuccess;
  }

  void saveSeenNotificationCount(int count) {
    notificationServiceInterface.saveSeenNotificationCount(count);
  }

  int? getSeenNotificationCount() {
    return notificationServiceInterface.getSeenNotificationCount();
  }

  void addSeenNotificationId(int id) {
    List<int> idList = [];
    idList.addAll(notificationServiceInterface.getNotificationIdList());
    idList.add(id);
    notificationServiceInterface.addSeenNotificationIdList(idList);
    update();
  }

  List<int>? getSeenNotificationIdList() {
    return notificationServiceInterface.getNotificationIdList();
  }
}
