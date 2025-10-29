import 'package:flutter/material.dart';
import 'package:hiali/helpers/helpers.dart';

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool emailNotifications = false;
  bool pushNotifications = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  void _loadNotificationSettings() {
    final user = CacheHelper.getUser();
    if (user != null && user['user'] != null) {
      setState(() {
        emailNotifications = (user['user']['email_notification'] ?? 0) == 1;
        pushNotifications = (user['user']['push_notification'] ?? 0) == 1;
      });
    }
  }

  void _updateNotificationSetting(String type, bool value) async {
    setState(() => _isLoading = true);
    
    try {
      // Send both notification settings, not just the one being changed
      final response = await ApiHelper.post('/user/update-notification-settings', {
        'email_notification': emailNotifications ? 1 : 0,
        'push_notification': pushNotifications ? 1 : 0,
      });

      if (response.success) {
        // Update local cache with both values
        final user = CacheHelper.getUser();
        if (user != null && user['user'] != null) {
          await CacheHelper.updateUserData({
            'email_notification': emailNotifications ? 1 : 0,
            'push_notification': pushNotifications ? 1 : 0,
          });
        }
        showCustomToast(context, "Success", "Notification settings updated");
      } else {
        // Revert the UI change
        setState(() {
          if (type == 'email_notification') {
            emailNotifications = !value;
          } else {
            pushNotifications = !value;
          }
        });
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      // Revert the UI change
      setState(() {
        if (type == 'email_notification') {
          emailNotifications = !value;
        } else {
          pushNotifications = !value;
        }
      });
      showCustomToast(context, "Error", "Failed to update notification settings");
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Color(0xFFF8F9FA),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(8),
            child: Icon(
              Icons.arrow_back,
              color: Color(0xFF1D1D1D),
              size: 24,
            ),
          ),
        ),
        title: Text(
          'Notification',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D1D1D),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFFFF7242)))
          : Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // Email Notification Setting
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 13, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                      border: Border.all(color: Color(0xFFE0E0E0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Email',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1D1D1D),
                          ),
                        ),
                        Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: emailNotifications,
                            onChanged: (value) {
                              setState(() {
                                emailNotifications = value;
                              });
                              _updateNotificationSetting('email_notification', value);
                            },
                            activeColor: Colors.white,
                            activeTrackColor: Color(0xFFFF7242),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Color(0xFFE0E0E0),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Push Notification Setting
                  Container(
                    margin: EdgeInsets.only(bottom: 16),
                    padding: EdgeInsets.symmetric(horizontal: 13, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                      border: Border.all(color: Color(0xFFE0E0E0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Push Notification',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1D1D1D),
                          ),
                        ),
                        Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: pushNotifications,
                            onChanged: (value) {
                              setState(() {
                                pushNotifications = value;
                              });
                              _updateNotificationSetting('push_notification', value);
                            },
                            activeColor: Colors.white,
                            activeTrackColor: Color(0xFFFF7242),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Color(0xFFE0E0E0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }
}