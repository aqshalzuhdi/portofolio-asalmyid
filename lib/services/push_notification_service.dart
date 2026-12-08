part of 'service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class _DeviceMeta {
  final String deviceId;
  final String platform;
  final String deviceName;
  final String appVersion;

  const _DeviceMeta({
    required this.deviceId,
    required this.platform,
    required this.deviceName,
    required this.appVersion,
  });
}

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        'asalmyid_high_importance',
        'HR & Visitor Alerts',
        description: 'Real-time notifications when HR or visitors view your CV and portfolio.',
        importance: Importance.max,
        playSound: true,
      );

  bool _initialized = false;
  String? _cachedToken;
  String? _inFlightSignature;
  VoidCallback? onForegroundNotificationReceived;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      const androidInit = AndroidInitializationSettings(
        '@drawable/ic_notification',
      );
      const darwinInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payloadStr = response.payload;
          if (payloadStr != null && payloadStr.isNotEmpty) {
            try {
              final decoded = jsonDecode(payloadStr);
              if (decoded is Map<String, dynamic>) {
                handleNotificationPayload(decoded);
              }
            } catch (_) {}
          }
        },
      );

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_androidChannel);

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        handleNotificationPayload(message.data);
      });

      FirebaseMessaging.instance.onRegistered.listen((String newToken) async {
        final clean = newToken.trim();
        if (clean.isEmpty) return;
        _cachedToken = clean;
        await _sendTokenToBackend(clean);
      });

      _initialized = true;
    } catch (e) {
      Utils.log('PushNotificationService.initialize error: $e');
    }
  }

  Future<void> handleInitialMessage() async {
    if (!_initialized) return;
    try {
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        handleNotificationPayload(initialMessage.data);
      }
    } catch (e) {
      Utils.log('PushNotificationService.handleInitialMessage error: $e');
    }
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final title =
        message.notification?.title ??
        message.data['title']?.toString() ??
        'Asal.My.ID';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    final notifId =
        Utils.toIntSafe(message.data['notification_id']) ??
        (DateTime.now().millisecondsSinceEpoch ~/ 1000);

    await _localNotifications.show(
      id: notifId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'hr_view_channel',
          'HR View Notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );

    onForegroundNotificationReceived?.call();
  }

  void handleNotificationPayload(Map<String, dynamic> data) {
    final notificationId = Utils.toIntSafe(data['notification_id']);
    if (notificationId != null && notificationId > 0) {
      dismissSystemNotification(
        notificationId: notificationId,
        title: data['title']?.toString(),
        body: data['body']?.toString(),
      );
      NotificationService().markAsRead(notificationId);
    }

    final jobApplicationId = Utils.toIntSafe(data['job_application_id']);
    if (jobApplicationId != null && jobApplicationId > 0) {
      Get.to(
        () => JobApplicationActivityPage(jobApplicationId: jobApplicationId),
      );
    } else {
      Get.to(() => const NotificationPage());
    }
  }

  Future<_DeviceMeta> _resolveDeviceMeta() async {
    final deviceInfo = DeviceInfoPlugin();
    String platform = 'android';
    String hardwareId = '';
    String deviceName = '';

    try {
      if (!kIsWeb && Platform.isAndroid) {
        platform = 'android';
        final android = await deviceInfo.androidInfo;
        hardwareId = android.id;
        deviceName = '${android.brand} ${android.model}'.trim();
      } else if (!kIsWeb && Platform.isIOS) {
        platform = 'ios';
        final ios = await deviceInfo.iosInfo;
        hardwareId = ios.identifierForVendor ?? '';
        deviceName = ios.name.trim();
      } else {
        platform = 'web';
      }
    } catch (_) {}

    final deviceId = await Session.getOrCreateDeviceId(hardwareId: hardwareId);
    String appVersion = '';
    try {
      appVersion = await Utils.getAppVersion();
    } catch (_) {}

    return _DeviceMeta(
      deviceId: deviceId,
      platform: platform,
      deviceName: deviceName,
      appVersion: appVersion,
    );
  }

  Future<void> _sendTokenToBackend(String rawToken) async {
    final cleanToken = rawToken.trim();
    if (cleanToken.isEmpty) return;

    final session = await Session.getSession();
    if (session == null || session.isEmpty) return;

    final signature = '$session|$cleanToken';
    if (_inFlightSignature == signature) return;
    _inFlightSignature = signature;

    try {
      final meta = await _resolveDeviceMeta();

      await NotificationDeviceService().sync(
        deviceId: meta.deviceId,
        platform: meta.platform,
        token: cleanToken,
        provider: 'fcm',
        deviceName: meta.deviceName,
        appVersion: meta.appVersion,
      );
    } catch (e) {
      Utils.log('PushNotificationService._sendTokenToBackend error: $e');
    } finally {
      if (_inFlightSignature == signature) {
        _inFlightSignature = null;
      }
    }
  }

  Future<void> syncDeviceToken({String? overrideToken}) async {
    if (!_initialized) return;

    try {
      final session = await Session.getSession();
      if (session == null || session.isEmpty) return;

      if (overrideToken != null && overrideToken.trim().isNotEmpty) {
        final clean = overrideToken.trim();
        _cachedToken = clean;
        await _sendTokenToBackend(clean);
        return;
      }

      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      await FirebaseMessaging.instance.register();

      if (_cachedToken != null && _cachedToken!.isNotEmpty) {
        await _sendTokenToBackend(_cachedToken!);
      }
    } catch (e) {
      Utils.log('PushNotificationService.syncDeviceToken error: $e');
    }
  }

  Future<void> revokeDeviceToken() async {
    _inFlightSignature = null;
    try {
      final meta = await _resolveDeviceMeta();
      await NotificationDeviceService().revoke(
        deviceId: meta.deviceId,
        provider: 'fcm',
      );
    } catch (e) {
      Utils.log('PushNotificationService.revokeDeviceToken error: $e');
    }
  }

  Future<void> dismissSystemNotification({
    int? notificationId,
    String? title,
    String? body,
  }) async {
    try {
      if (notificationId != null && notificationId > 0) {
        await _localNotifications.cancel(id: notificationId);
      }

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin == null) return;

      final activeNotifications = await androidPlugin.getActiveNotifications();
      for (final active in activeNotifications) {
        final activeId = active.id;
        if (activeId == null) continue;

        final payload = active.payload ?? '';
        final matchesId =
            notificationId != null &&
            notificationId > 0 &&
            activeId == notificationId;
        final matchesPayload =
            notificationId != null &&
            notificationId > 0 &&
            (payload.contains('"notification_id":$notificationId') ||
                payload.contains('"notification_id":"$notificationId"'));
        final matchesContent =
            title != null &&
            title.isNotEmpty &&
            active.title == title &&
            (body == null || body.isEmpty || active.body == body);
        final isAppChannel = active.channelId == _androidChannel.id;

        if (matchesId || matchesPayload || (isAppChannel && matchesContent)) {
          await _localNotifications.cancel(id: activeId, tag: active.tag);
        }
      }
    } catch (e) {
      Utils.log('PushNotificationService.dismissSystemNotification error: $e');
    }
  }

  Future<void> dismissAllSystemNotifications() async {
    try {
      await _localNotifications.cancelAll();
    } catch (e) {
      Utils.log(
        'PushNotificationService.dismissAllSystemNotifications error: $e',
      );
    }
  }
}
