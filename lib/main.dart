// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

const String webVapidKey =
    'BEg51CPPFQRXnqtA34gwvYZ1IIsFCsNYFrM5Yf3YrLOcF9uM-4RDI0R9RV4HhKHzhL76MrOjklLu4DIWZWM880A';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PushNotificationPage(),
    );
  }
}

class PushNotificationPage extends StatefulWidget {
  const PushNotificationPage({super.key});

  @override
  State<PushNotificationPage> createState() => _PushNotificationPageState();
}

class _PushNotificationPageState extends State<PushNotificationPage> {
  String tokenText = 'Token loading...';
  String titleText = 'No notification yet';
  String bodyText = '';
  String firebaseStatus = 'No Firebase save yet';

  @override
  void initState() {
    super.initState();
    setupFirebaseMessaging();
  }

  Future<void> setupFirebaseMessaging() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;

      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('Permission: ${settings.authorizationStatus}');

      String? token;

      if (kIsWeb) {
        token = await messaging.getToken(
          vapidKey: webVapidKey,
        );
      } else {
        token = await messaging.getToken();
      }

      setState(() {
        tokenText = token ?? 'Token not found';
      });

      debugPrint('FCM TOKEN: $token');

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        String title = message.notification?.title ?? 'No title';
        String body = message.notification?.body ?? 'No body';

        setState(() {
          titleText = title;
          bodyText = body;
        });

        debugPrint('Foreground notification: $title');
      });
    } catch (e) {
      setState(() {
        tokenText = 'Error: $e';
      });

      debugPrint('FCM setup error: $e');
    }
  }

  Future<void> saveMessageToFirebase(String title, String body) async {
    try {
      await FirebaseFirestore.instance.collection('button_notifications').add({
        'title': title,
        'body': body,
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        firebaseStatus = 'Message saved to Firebase Firestore';
      });

      debugPrint('Message saved to Firebase');
    } catch (e) {
      setState(() {
        firebaseStatus = 'Firebase save error: $e';
      });

      debugPrint('Firebase save error: $e');
    }
  }

  Future<void> showButtonNotification() async {
    if (!kIsWeb) {
      setState(() {
        titleText = 'Web only';
        bodyText = 'This button notification works on Chrome web only.';
      });
      return;
    }

    try {
      String permission = html.Notification.permission ?? 'default';

      if (permission != 'granted') {
        permission = await html.Notification.requestPermission() ?? 'default';
      }

      if (permission == 'granted') {
        const String notificationTitle = 'Button Notification';
        const String notificationBody =
            'The notification was triggered when the button was clicked..';

        html.Notification(
          'Hello Kavindu',
          body: 'When I clicked the button, the notification came.!',
          icon: '/icons/Icon-192.png',
        );

        await saveMessageToFirebase(
          notificationTitle,
          notificationBody,
        );

        setState(() {
          titleText = notificationTitle;
          bodyText = notificationBody;
        });
      } else {
        setState(() {
          titleText = 'Permission denied';
          bodyText = 'Allow Chrome notification permission.';
        });
      }
    } catch (e) {
      setState(() {
        titleText = 'Notification error';
        bodyText = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FF),
      appBar: AppBar(
        title: const Text('Flutter Web Push Notification'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.notifications_active,
              size: 80,
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            const Text(
              'Last Notification',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: ListTile(
                title: Text(titleText),
                subtitle: Text(bodyText),
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: showButtonNotification,
              icon: const Icon(Icons.notifications),
              label: const Text('Show Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.cloud_done, color: Colors.green),
                title: const Text('Firebase Status'),
                subtitle: Text(firebaseStatus),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'FCM Token',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  tokenText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}