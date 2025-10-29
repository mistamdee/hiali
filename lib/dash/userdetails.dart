import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class ApplicantDetailsScreen extends StatefulWidget {
  final String applicationId;
  final Map<String, dynamic>? applicantData;

  ApplicantDetailsScreen({
    Key? key,
    required this.applicationId,
    this.applicantData,
  }) : super(key: key);

  @override
  _ApplicantDetailsScreenState createState() => _ApplicantDetailsScreenState();
}

class _ApplicantDetailsScreenState extends State<ApplicantDetailsScreen> {
  String selectedStatus = 'Pending';
  Map<String, dynamic>? applicantDetails;
  bool isLoading = false;
  bool isUpdatingStatus = false;
  bool isDownloading = false;
  
  List<String> statuses = ['pending', 'reviewed', 'shortlisted', 'hired', 'rejected'];
  Map<String, String> statusDisplayNames = {
    'pending': 'Pending',
    'reviewed': 'Reviewed',
    'shortlisted': 'Shortlisted',
    'hired': 'Hired',
    'rejected': 'Rejected'
  };

  @override
  void initState() {
    super.initState();
    if (widget.applicantData != null) {
      applicantDetails = widget.applicantData;
      selectedStatus = applicantDetails!['status'] ?? 'pending';
    } else {
      _loadApplicantDetails();
    }
  }

  Future<void> _loadApplicantDetails() async {
    setState(() => isLoading = true);
    
    try {
      final response = await ApiHelper.get('/user/application-details/${widget.applicationId}');
      
      if (response.success) {
        setState(() {
          applicantDetails = response.data['application'];
          selectedStatus = applicantDetails!['status'] ?? 'pending';
          isLoading = false;
        });
        print(applicantDetails);
      } else {
        showCustomToast(context, 'Error', response.message);
        setState(() => isLoading = false);
      }
    } catch (e) {
      showCustomToast(context, 'Error', 'Failed to load applicant details');
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateApplicationStatus(String newStatus) async {
    if (isUpdatingStatus) return;
    
    setState(() => isUpdatingStatus = true);
    
    try {
      print(widget.applicationId);
      final response = await ApiHelper.put('/user/update-application-status', {
        'application_id': widget.applicationId,
        'status': newStatus,
      });
      
      if (response.success) {
        setState(() {
          selectedStatus = newStatus;
          if (applicantDetails != null) {
            applicantDetails!['status'] = newStatus;
          }
        });
        showCustomToast(context, 'Success', 'Status updated successfully');
      } else {
        showCustomToast(context, 'Error', response.message);
      }
    } catch (e) {
      showCustomToast(context, 'Error', 'Failed to update status');
    } finally {
      setState(() => isUpdatingStatus = false);
    }
  }


Future<void> _downloadResume() async {
  if (applicantDetails == null || applicantDetails!['resume'] == null) return;

  final resumePath = applicantDetails!['resume'];
  final baseUrl = 'https://hiali.getseesail.com';
  final encodedUrl = Uri.encodeFull(
    '$baseUrl/${resumePath.replaceFirst(RegExp(r"^/"), "")}',
  );

  
  try {
    // Fetch PDF
    setState(() => isDownloading = true);
    final response = await http.get(Uri.parse(encodedUrl));
    if (response.statusCode == 200) {
      // Get downloads directory
      final dir = await getExternalStorageDirectory(); // Android scoped storage
      final downloadsDir = Directory('/storage/emulated/0/Download'); // Standard Downloads
      final saveDir = downloadsDir.existsSync() ? downloadsDir : dir!;

      // Save file
      final file = File('${saveDir.path}/resume_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(response.bodyBytes);

      showCustomToast(context, 'Success', 'File saved to: ${file.path}');
      
    } else {
      showCustomToast(context, 'Error', 'Failed to download file');
    }
    setState(() => isDownloading = false);
  } catch (e) {
    setState(() => isDownloading = false);
    showCustomToast(context, 'Error', 'Could not download resume');
  }
}


  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xFFFF6B35);
      case 'hired':
        return Colors.green;
      case 'shortlisted':
        return Colors.blue;
      case 'reviewed':
        return Colors.grey[600]!;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey[600]!;
    }
  }

  Color getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xFFFF6B35).withOpacity(0.15);
      case 'hired':
        return Colors.green.withOpacity(0.15);
      case 'shortlisted':
        return Colors.blue.withOpacity(0.15);
      case 'reviewed':
        return Colors.grey[400]!.withOpacity(0.15);
      case 'rejected':
        return Colors.red.withOpacity(0.15);
      default:
        return Colors.grey[400]!.withOpacity(0.15);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35))),
      );
    }

    if (applicantDetails == null) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.arrow_back, color: Colors.black, size: 24),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Text('Failed to load applicant details'),
                ),
              ),
            ],
          ),
        ),
      );
    }

 
   
    final fullName = applicantDetails!['username'] ?? '';
    final email = applicantDetails!['email'] ?? '';
    final phone = applicantDetails!['phone'] ?? '';
    final jobLocation = applicantDetails!['job_location'] ?? '';
    final userLocation = applicantDetails!['user_location'] ?? '';
    final resumeName = applicantDetails!['resume']?.split('/').last ?? 'Resume';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.black,
                        size: 24,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Applicant Details',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 24),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Contact Information
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Contact information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              
              SizedBox(height: 16),
              
              // Contact Info Container
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      // Fullname
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[200]!),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Fullname',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    fullName.isNotEmpty ? fullName : 'N/A',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Email
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[200]!),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Email address',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    email.isNotEmpty ? email : 'N/A',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                 
                 // Add this after the Email section in the Contact Information container:

// About Us
Container(
  padding: EdgeInsets.all(16),
  child: Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 4),
            Text(
              applicantDetails!['about'] ?? 'N/A', // or whatever field name you use
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              maxLines: null, // Allows multiple lines
            ),
          ],
        ),
      ),
    ],
  ),
),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 32),
              
              // Job Information
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Job information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              
              SizedBox(height: 16),
              
              // Job Info Container
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      // Job Title
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[200]!),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Job Title',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    applicantDetails!['job_title'] ?? 'N/A',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Work fit (Job Location)
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[200]!),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Work fit',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    jobLocation.isNotEmpty ? jobLocation : 'N/A',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Location
                      Container(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Location',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    userLocation.isNotEmpty ? userLocation : 'N/A',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 32),
              
              // Resume
              if (applicantDetails!['resume'] != null) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Resume',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                
                SizedBox(height: 16),
                
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: isDownloading ? null : _downloadResume,
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/pdf.svg',
                            width: 40,
                            height: 40,
                          ),
                          
                          SizedBox(width: 16),
                          
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'File name',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  resumeName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          isDownloading
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.grey[600],
                                strokeWidth: 2,
                              ),
                            )
                          :
                          Icon(
                            Icons.download_outlined,
                            color: Colors.grey[600],
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 32),
              ]else ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Resume',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                
                SizedBox(height: 16),
                
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Text(
                    'No resume added yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red[600],
                    ),
                  ),
                ),
              ],
              
              // Update Status
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Update Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              
              SizedBox(height: 16),
              
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: statuses.map((status) {
                    bool isSelected = selectedStatus == status;
                    String displayName = statusDisplayNames[status] ?? status;
                    return GestureDetector(
                      onTap: isUpdatingStatus ? null : () {
                        if (status != selectedStatus) {
                          _updateApplicationStatus(status);
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? getStatusBackgroundColor(status) : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: isSelected ? getStatusColor(status) : Colors.grey[300]!,
                          ),
                        ),
                        child: isUpdatingStatus && status == selectedStatus
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: getStatusColor(status),
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              displayName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: isSelected ? getStatusColor(status) : Colors.black,
                              ),
                            ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}