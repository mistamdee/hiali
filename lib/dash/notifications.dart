import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hiali/dash/myjobdetails.dart';
import 'package:hiali/helpers/helpers.dart'; 
import 'package:hiali/dash/job_details.dart';
import 'package:hiali/dash/components/job_stack.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends StatefulWidget {
  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> notifications = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final response = await ApiHelper.get('/user/notifications');
      
      if (response.success) {
        final List<dynamic> notificationsData = response.data['notifications'];
        
        setState(() {
          notifications = notificationsData
              .map((notification) => NotificationItem.fromJson(notification))
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to load notifications';
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(int notificationId, int index) async {
    try {
      final response = await ApiHelper.post('/user/notifications/mark-read', {
        'notification_id': notificationId,
      });

      if (response.success) {
        setState(() {
          notifications[index].isRead = true;
        });
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to mark notification as read", isSuccess: false);
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final response = await ApiHelper.post('/user/notifications/mark-all-read', {});

      if (response.success) {
        setState(() {
          for (var notification in notifications) {
            notification.isRead = true;
          }
        });
        showCustomToast(context, "Success", "All notifications marked as read", isSuccess: true);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to mark all as read", isSuccess: false);
    }
  }

  Future<void> _deleteNotification(int notificationId, int index) async {
    try {
      final response = await ApiHelper.post('/user/notifications/delete', {
        'notification_id': notificationId,
      });

      if (response.success) {
        setState(() {
          notifications.removeAt(index);
        });
        showCustomToast(context, "Success", "Notification deleted", isSuccess: true);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to delete notification", isSuccess: false);
    }
  }

  Future<void> _handleNotificationAction(NotificationItem notification) async {
    // Mark as read first
    int index = notifications.indexOf(notification);
    if (!notification.isRead && index != -1) {
      await _markAsRead(notification.id, index);
    }

    // Navigate based on type
    switch (notification.type) {
      case 'job_application':
        // Navigate to applicants screen for this specific job
        if (notification.data != null && notification.data!['job_id'] != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ApplicantsScreen(
                jobId: notification.data!['job_id'].toString(),
                jobTitle: notification.data!['job_title'] ?? '',
              ),
            ),
          );
        } else {
          showCustomToast(context, "Error", "Job information not available", isSuccess: false);
        }
        break;
        
      case 'job_status':
        // Navigate to job details screen for the specific job
        if (notification.data != null && notification.data!['job_id'] != null) {
          await _loadJobDetailsAndNavigate(notification.data!['job_id']);
        } else {
          showCustomToast(context, "Error", "Job information not available", isSuccess: false);
        }
        break;
        
      case 'message':
        // Navigate to messages/chat
        showCustomToast(context, "Info", "Messages screen coming soon", isSuccess: true);
        break;
        
      default:
        // Show details modal
        _showJobDetails(notification);
        break;
    }
  }

  Future<void> _loadJobDetailsAndNavigate(dynamic jobId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
        ),
      );

      final response = await ApiHelper.get('/user/job-details?job_id=$jobId');
      
      Navigator.pop(context); // Close loading dialog

      if (response.success) {
        final jobData = response.data['job'];
        JobCard job = _mapJobToCard(jobData);
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobDetailsScreen(
              job: job,
              onSave: (job, isSaved) {},
            ),
          ),
        );
      } else {
        showCustomToast(context, "Error", "Failed to load job details", isSuccess: false);
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      showCustomToast(context, "Error", "Failed to load job details", isSuccess: false);
    }
  }

  JobCard _mapJobToCard(Map<String, dynamic> job) {
    return JobCard(
      id: job['id'],
      company: job['company'] ?? 'Unknown Company',
      title: job['title'] ?? 'Unknown Position',
      payment: job['payment'],
      salary: job['salary'] ?? 'Salary not specified',
      location: job['location'] ?? 'Location not specified',
      tags: List<String>.from(job['tags'] ?? []),
      backgroundImage: job['image'],
      description: job['description'],
      requirement: job['requirement'],
      category: job['category'],
      postedBy: job['posted_by'],
      isSaved: job['is_saved'] ?? false,
      hasApplied: job['has_applied'] ?? false,
      applicationStatus: job['application_status'],
      isVerified: job['verified'] ?? false,
    );
  }

  void _showJobDetails(NotificationItem notification) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notification Details',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _getNotificationIconColor(notification.type),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Icon(
                        _getNotificationIcon(notification.type),
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      notification.title,
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      timeago.format(notification.createdAt),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Description',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      notification.description,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: Colors.grey[700],
                        height: 1.6,
                      ),
                    ),
                    SizedBox(height: 32),
                    
                    // Add View Action Button
                    if (notification.type == 'job_application' || notification.type == 'job_status')
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _handleNotificationAction(notification);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFFF6B35),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                notification.type == 'job_application' 
                                  ? 'View Applicants' 
                                  : 'View Job Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 12),
                        ],
                      ),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        actions: [
          if (notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Mark all read',
                style: TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }
    
    if (_hasError) {
      return _buildErrorState();
    }
    
    if (notifications.isEmpty) {
      return _buildEmptyState();
    }
    
    return RefreshIndicator(
      onRefresh: _loadNotifications,
      color: Color(0xFFFF6B35),
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return _buildNotificationItem(notification, index);
        },
      ),
    );
  }

  Widget _buildNotificationItem(NotificationItem notification, int index) {
    return Dismissible(
      key: Key(notification.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.only(right: 16),
        margin: EdgeInsets.only(bottom: 12),
        child: Icon(
          Icons.delete,
          color: Colors.white,
          size: 24,
        ),
      ),
      onDismissed: (direction) {
        _deleteNotification(notification.id, index);
      },
      child: GestureDetector(
        onTap: () {
          _handleNotificationAction(notification);
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: notification.isRead ? Colors.white : Color(0xFFFF6B35).withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: notification.isRead ? Colors.grey[200]! : Color(0xFFFF6B35).withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getNotificationIconColor(notification.type),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getNotificationIcon(notification.type),
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Color(0xFFFF6B35),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      notification.description,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      timeago.format(notification.createdAt),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[500],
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

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'job_application':
        return Icons.work;
      case 'job_status':
        return Icons.assignment_turned_in;
      case 'message':
        return Icons.message;
      case 'system':
        return Icons.settings;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationIconColor(String type) {
    switch (type) {
      case 'job_application':
        return Color(0xFFFF6B35);
      case 'job_status':
        return Colors.green;
      case 'message':
        return Colors.blue;
      case 'system':
        return Colors.grey;
      default:
        return Color(0xFFFF6B35);
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Color(0xFFFF6B35),
          ),
          SizedBox(height: 16),
          Text(
            'Loading notifications...',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'Failed to load notifications',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadNotifications,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFF6B35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Try Again',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[300],
          ),
          SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "You'll see important updates here",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationItem {
  final int id;
  final String title;
  final String description;
  final String type;
  bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.data,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'general',
      isRead: json['is_read'] == 1,
      createdAt: DateTime.parse(json['created_at']),
      data: json['data'] is Map ? Map<String, dynamic>.from(json['data']) : null,
    );
  }
}