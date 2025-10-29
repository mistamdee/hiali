import 'package:flutter/material.dart';
import 'package:hiali/dash/notifications.dart';
import 'package:hiali/helpers/helpers.dart'; 

class NotificationBell extends StatefulWidget {
  @override
  _NotificationBellState createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int unreadCount = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiHelper.get('/user/notifications/unread-count');
      
      if (response.success) {
        setState(() {
          unreadCount = response.data['unread_count'] ?? 0;
        });
      }
    } catch (e) {
      print('Error loading notification count: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onNotificationTap() async {
    // Navigate to notifications screen
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsScreen(),
      ),
    );

    // Refresh count when returning from notifications screen
    if (result == true) {
      _loadUnreadCount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onNotificationTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            // Bell icon
            Center(
              child: Icon(
                Icons.notifications_outlined,
                size: 24,
                color: Colors.black87,
              ),
            ),
            
            // Notification count badge
          // Notification count badge
if (unreadCount > 0)
  Positioned(
    top: 8,
    right: 8,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      constraints: BoxConstraints(
        minWidth: 18,
        minHeight: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Center(
        child: Text(
          unreadCount > 99 ? '99+' : unreadCount.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  ),
            // Loading indicator
            if (_isLoading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[600]!),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}