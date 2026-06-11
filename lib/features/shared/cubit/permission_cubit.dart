import 'package:bloc/bloc.dart';
import 'package:taskee/features/todo/data/datasource/notification_service.dart';

class PermissionState {
  const PermissionState({
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
  });

  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;

  bool get allGranted => notificationsAllowed && exactAlarmsAllowed;
}

class PermissionCubit extends Cubit<PermissionState> {
  PermissionCubit(this._notificationService)
      : super(const PermissionState(
          notificationsAllowed: true,
          exactAlarmsAllowed: true,
        ));

  final NotificationService _notificationService;

  Future<void> checkPermissions() async {
    final hasNotif = await _notificationService.hasNotificationPermission();
    final hasExact = await _notificationService.hasExactAlarmPermission();
    emit(PermissionState(
      notificationsAllowed: hasNotif,
      exactAlarmsAllowed: hasExact,
    ));
  }

  Future<void> requestNotificationPermission() async {
    await _notificationService.requestNotificationPermission();
    await checkPermissions();
  }

  Future<void> requestExactAlarmPermission() async {
    await _notificationService.requestExactAlarmPermission();
    await checkPermissions();
  }
}