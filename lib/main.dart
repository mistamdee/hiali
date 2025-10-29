import 'package:flutter/material.dart';
import 'package:hiali/auth/interests.dart';
import 'package:hiali/auth/register.dart';
import 'package:hiali/auth/startup.dart';
import 'package:hiali/dash/components/job_stack.dart';
import 'package:hiali/dash/index.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hiali/dash/job_details.dart';
import 'package:hiali/dash/myjobdetails.dart';
import 'package:hiali/dash/myjobs.dart';
import 'package:hiali/dash/profile.dart';
import 'package:hiali/dash/savedjobs.dart';
import 'package:hiali/dash/userdetails.dart';
import 'package:hiali/helpers/cache_helper.dart';
import 'package:hiali/helpers/user_helper.dart';
import 'package:app_links/app_links.dart';
import 'dart:convert';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Background message: ${message.notification?.title}');
}

// Notification Service Class
class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static GlobalKey<NavigatorState>? navigatorKey;
  
  static Future<void> initialize(GlobalKey<NavigatorState> navKey) async {
    navigatorKey = navKey;
    
    // Initialize Firebase
    // await Firebase.initializeApp(
    //        options: DefaultFirebaseOptions.currentPlatform,

    // );
    
    // Request permissions
    await _requestPermissions();
    
    // Initialize local notifications
    await _initializeLocalNotifications();
    
    // Configure FCM
    await _configureFCM();
    
    // Get and save FCM token
    await _saveFCMToken();
    print("FCM TOKEN: ${CacheHelper.getFCMToken()}");
  }
  
  static Future<void> _requestPermissions() async {
    if (Platform.isIOS) {
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    }
    
    if (Platform.isAndroid) {
      await Permission.notification.request();
    }
  }
  
  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );
    
    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );
    
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }
  
  static Future<void> _configureFCM() async {
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    
    RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  
  
  static Future<void> _saveFCMToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      print('FCM Token: ------------------------$token');
      if (token != null) {
        await CacheHelper.saveFCMToken(token);
        print('FCM Token: $token');
      }
    } catch (e) {
       print('FCM Token: ------------------------${e.toString()}');
      print('Error getting FCM token: $e');
    }
    
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      CacheHelper.saveFCMToken(newToken);
    });
  }
  
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Foreground message: ${message.notification?.title}');
    await _showLocalNotification(message);
  }
  
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'hiali_channel',
      'Hiali Notifications',
      channelDescription: 'Notifications for Hiali app',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Hiali',
      message.notification?.body ?? '',
      platformChannelSpecifics,
      payload: jsonEncode(message.data),
    );
  }
  
  static void _onNotificationTap(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
    if (response.payload != null && navigatorKey?.currentContext != null) {
      try {
        final data = jsonDecode(response.payload!);
        _navigateBasedOnNotification(data);
      } catch (e) {
        print('Error parsing notification payload: $e');
      }
    }
  }
  
  static void _handleNotificationTap(RemoteMessage message) {
    print('Notification opened app: ${message.data}');
    _navigateBasedOnNotification(message.data);
  }
  
  static void _navigateBasedOnNotification(Map<String, dynamic> data) {
    if (navigatorKey?.currentContext == null) return;
    
    final context = navigatorKey!.currentContext!;
    
    switch (data['type']) {
      case 'new_job':
        Navigator.pushReplacementNamed(context, '/dash');
        break;
      case 'job_application':
        if (data['job_id'] != null) {
          Navigator.pushNamed(
            context, 
            '/jobapplicants',
            arguments: {
              'jobId': data['job_id'],
              'jobTitle': data['job_title'] ?? 'Job Details'
            }
          );
        }
        break;
      case 'saved_jobs':
        Navigator.pushNamed(context, '/savedjobs');
        break;
      default:
        Navigator.pushReplacementNamed(context, '/dash');
    }
  }
  
  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }
  
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }
  
  static Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase already initialized: $e');
  }
  
  runApp(HialiApp());
}
class HialiApp extends StatefulWidget {
  @override
  _HialiAppState createState() => _HialiAppState();
}

class _HialiAppState extends State<HialiApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  late AppLinks _appLinks;
  bool _notificationsInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  void _initializeApp() async {
    _initDeepLinks();
    await _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    try {
      await NotificationService.initialize(navigatorKey);
      setState(() {
        _notificationsInitialized = true;
      });
      print('Notifications initialized successfully');
    } catch (e) {
      print('Error initializing notifications: $e');
      setState(() {
        _notificationsInitialized = true; // Continue even if notifications fail
      });
    }
  }

  void _initDeepLinks() async {
    _appLinks = AppLinks();
    _appLinks.uriLinkStream.listen((Uri uri) {
      _handleDeepLink(uri);
    });

    final Uri? initialUri = await _appLinks.getInitialLink();
    if (initialUri != null && !await CacheHelper.isDeepLinkHandled(initialUri.toString())) {
      await CacheHelper.markDeepLinkHandled(initialUri.toString());
      Future.delayed(Duration(milliseconds: 500), () {
        _handleDeepLink(initialUri);
      });
    }
  }

  void _handleDeepLink(Uri uri) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    _processDeepLink(context, uri);
  }

void _processDeepLink(BuildContext context, Uri uri) async {
  if (uri.scheme == 'hiali') {
    if (await UserHelper.isLoggedIn()) {
      Navigator.pushReplacementNamed(context, '/dash');
      return;
    }
 
    switch (uri.host) {
      case 'verify-success':
        _handleVerificationSuccess(context, uri);
        break;
      case 'error':
        _handleVerificationError(context, uri);
        break;
      case 'job':
        _handleJobDeepLink(context, uri);
        break;
    }
  }
}


void _handleJobDeepLink(BuildContext context, Uri uri) async {
  try {
    final String? jobData = uri.queryParameters['job'];
    
    if (jobData != null) {
      // Decode the job data
      final String jobDataJson = Uri.decodeComponent(jobData);
      final Map<String, dynamic> jobJson = json.decode(jobDataJson);
      
      // Create JobCard from the data
      final JobCard job = JobCard(
        id: jobJson['id'],
        company: jobJson['company'] ?? 'Unknown Company',
        title: jobJson['title'] ?? 'Unknown Position',
        payment: jobJson['payment'],
        salary: jobJson['salary'] ?? 'Salary not specified',
        location: jobJson['location'] ?? 'Location not specified',
        tags: List<String>.from(jobJson['tags'] ?? []),
        backgroundImage: jobJson['image'],
        description: jobJson['description'],
        requirement: jobJson['requirement'],
        category: jobJson['category'],
        postedBy: jobJson['posted_by'],
        isSaved: jobJson['is_saved'] ?? false,
        hasApplied: jobJson['has_applied'] ?? false,
        applicationStatus: jobJson['application_status'],
      );
      
      // Navigate to job details
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JobDetailsScreen(job: job),
        ),
      );
    }
  } catch (e) {
    print('Error handling job deep link: $e');
    // Fallback to dashboard
    Navigator.pushReplacementNamed(context, '/dash');
  }
}

  void _handleVerificationSuccess(BuildContext context, Uri uri) async {
    try {
      final String? token = uri.queryParameters['token'];
      final String? userDataEncoded = uri.queryParameters['user'];

      if (token != null && userDataEncoded != null) {
        final String userDataJson = Uri.decodeComponent(userDataEncoded);
        final Map<String, dynamic> userData = json.decode(userDataJson);

        await CacheHelper.saveToken(token);
        await CacheHelper.saveUser(userData); 
        await UserHelper.refreshUserData();

        // Subscribe to user-specific notifications
        if (_notificationsInitialized) {
          String userId = userData['id']?.toString() ?? '';
          if (userId.isNotEmpty) {
            await NotificationService.subscribeToTopic('user_$userId');
            await NotificationService.subscribeToTopic('general_notifications');
          }
        }

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => Interests(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      _showVerificationError(context, "Failed to process verification");
    }
  }

  void _handleVerificationError(BuildContext context, Uri uri) {
    final String? message = uri.queryParameters['message'];
    String errorMessage = "Verification failed";

    switch (message) {
      case 'invalid_token':
        errorMessage = "Invalid or expired verification link";
        break;
      case 'already_verified':
        errorMessage = "Email is already verified";
        break;
      default:
        errorMessage = message ?? "Verification failed";
    }

    _showVerificationError(context, errorMessage);
  }

  void _showVerificationError(BuildContext context, String message) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => RegisterWithMessage(
          message: message,
          isSuccess: false,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hiali',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: ThemeData(
        primaryColor: Color(0xFF6C63FF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => AppInitializer(),
        '/startup': (context) => Startup(),
        '/register': (context) => Register(),
        '/dash': (context) => MainDashboard(),
        '/jobapplicants': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return ApplicantsScreen(
            jobId: args?['jobId'] ?? "", 
            jobTitle: args?['jobTitle'] ?? ""
          );
        },
        '/savedjobs': (context) => SavedJobsScreen(),
        '/myjobs': (context) => MyJobsScreen(),
        '/userdetails': (context) => ApplicantDetailsScreen(applicationId: "",),
      },
    );
  }
}

class AppInitializer extends StatefulWidget {
  @override
  _AppInitializerState createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

 void _checkAuthState() async {
  await Future.delayed(Duration(milliseconds: 1200));
  print("ok testing");
  
  bool isLoggedIn = await UserHelper.isLoggedIn();
  print("Is logged in: $isLoggedIn");
  
  if (isLoggedIn) {
    print("Navigating to dash...");
    try {
      String? userId = await UserHelper.getUserId();
      print("User ID: $userId");
      if (userId != null && userId.isNotEmpty) {
        await NotificationService.subscribeToTopic('user_$userId');
        await NotificationService.subscribeToTopic('general_notifications');
      }
    } catch (e) {
      print('Error subscribing to notification topics: $e');
    }
    Navigator.pushReplacementNamed(context, '/dash');
    print("Navigation called");
  } else {
    print("Navigating to startup...");
    Navigator.pushReplacementNamed(context, '/startup');
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).padding.top,
            color: Color(0xFFF8F9FA),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(flex: 2),
                Image.asset('assets/logo.png', height: 34),
                Spacer(flex: 3),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      Text(
                        'Your Career, One Swipe Away',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Skip the hassle. Find the right job in seconds.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MainDashboard extends StatefulWidget {
  @override
  _MainDashboardState createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    Dash(),
    SavedJobsScreen(),
    MyJobsScreen(),
    ProfileScreen(),
  ];

  final List<Map<String, String>> _navItems = [
    {'icon': 'assets/icons/discover.svg', 'label': 'Discover'},
    {'icon': 'assets/icons/bookmark.svg', 'label': 'Saved'},
    {'icon': 'assets/icons/book.svg', 'label': 'My Jobs'},
    {'icon': 'assets/icons/profile.svg', 'label': 'Profile'},
  ];

  @override
  void initState() {
    super.initState();
    UserHelper.refreshUserData();
    _setupUserNotifications();
  }

  void _setupUserNotifications() async {
    try {
      // Subscribe to user-specific notifications
      String? userId = await UserHelper.getUserId(); // You need to implement this
      if (userId != null && userId.isNotEmpty) {
        await NotificationService.subscribeToTopic('user_$userId');
        await NotificationService.subscribeToTopic('job_alerts');
        print('Subscribed to user notifications');
      }
    } catch (e) {
      print('Error setting up user notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(13),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_navItems.length, (index) {
              return _buildNavItem(
                index,
                _navItems[index]['icon']!,
                _navItems[index]['label']!,
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String iconPath, String label) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 20 : 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFE4E7EC) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 24,
              height: 24,
              color: isSelected ? Colors.black : Colors.grey[600],
            ),
            if (isSelected) ...[
              SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SavedScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Saved Jobs')),
    );
  }
}

class AppliedScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Applied Jobs')),
    );
  }
}

class InterestsWithMessage extends StatefulWidget {
  final String message;
  final bool isSuccess;

  const InterestsWithMessage({
    Key? key,
    required this.message,
    required this.isSuccess,
  }) : super(key: key);

  @override
  _InterestsWithMessageState createState() => _InterestsWithMessageState();
}

class _InterestsWithMessageState extends State<InterestsWithMessage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showMessage();
    });
  }

  void _showMessage() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.message),
        backgroundColor: widget.isSuccess ? Colors.green : Colors.red,
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Interests();
  }
}

class RegisterWithMessage extends StatefulWidget {
  final String message;
  final bool isSuccess;

  const RegisterWithMessage({
    Key? key,
    required this.message,
    required this.isSuccess,
  }) : super(key: key);

  @override
  _RegisterWithMessageState createState() => _RegisterWithMessageState();
}

class _RegisterWithMessageState extends State<RegisterWithMessage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showMessage();
    });
  }

  void _showMessage() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.message),
        backgroundColor: widget.isSuccess ? Colors.green : Colors.red,
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Register();
  }
}