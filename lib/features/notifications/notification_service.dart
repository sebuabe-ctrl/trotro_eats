import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationService {
  NotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const orders = AndroidNotificationChannel(
    'order_updates',
    'Order updates',
    description: 'Changes to the status of your orders',
    importance: Importance.high,
  );

  static const promos = AndroidNotificationChannel(
    'promotions',
    'Promotions',
    description: 'Offers from campus vendors',
    importance: Importance.low,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init(void Function(String? payload) onTap) async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (r) => onTap(r.payload),
    );
    await _android?.createNotificationChannel(orders);
    await _android?.createNotificationChannel(promos);
  }

  Future<bool> requestPermission() async {
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// The payload of the notification that started the app, if any.
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details!.notificationResponse?.payload;
  }

  Future<void> showOrderUpdate({
    required int id,
    required String body,
    required String orderId,
  }) {
    return _plugin.show(
      id: id,
      title: 'TroTro Eats',
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          orders.id,
          orders.name,
          channelDescription: orders.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: orderId,
    );
  }

  Future<void> showPromo(String body) {
    return _plugin.show(
      id: 999,
      title: 'Today on campus',
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          promos.id,
          promos.name,
          channelDescription: promos.description,
          importance: Importance.low,
        ),
      ),
    );
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(FlutterLocalNotificationsPlugin()),
);
