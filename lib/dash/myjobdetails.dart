import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hiali/dash/userdetails.dart';
import 'package:hiali/helpers/helpers.dart';

class ApplicantsScreen extends StatefulWidget {
  final String jobId;
  final String jobTitle;

  ApplicantsScreen({Key? key, required this.jobId, this.jobTitle = ''})
    : super(key: key);

  @override
  _ApplicantsScreenState createState() => _ApplicantsScreenState();
}

class _ApplicantsScreenState extends State<ApplicantsScreen> {
  String selectedTab = 'All';
  List<Map<String, dynamic>> applicants = [];
  bool isLoading = true;
  String jobTitle = '';

  List<String> tabs = ['All', 'pending', 'reviewed', 'shortlisted', 'hired'];
  Map<String, String> tabDisplayNames = {
    'All': 'All',
    'pending': 'Pending',
    'reviewed': 'Reviewed',
    'shortlisted': 'Shortlisted',
    'hired': 'Hired',
  };

  @override
  void initState() {
    super.initState();
    jobTitle = widget.jobTitle;
    _loadApplicants();
  }

  Future<void> _loadApplicants({String? status}) async {
    setState(() => isLoading = true);

    try {
      print(
        'Loading applicants for job ID: ${widget.jobId} with status: $status',
      );
      String endpoint = '/user/job-applicants';
      String queryParams = 'job_id=${widget.jobId}';
      if (status != null && status != 'All') {
        queryParams += '&status=$status';
      }
      endpoint = '$endpoint?$queryParams';

      final response = await ApiHelper.get(endpoint);
      print(response.data);
      if (response.success) {
        setState(() {
          applicants = List<Map<String, dynamic>>.from(
            response.data['applicants'] ?? [],
          );
          if (jobTitle.isEmpty) {
            jobTitle = response.data['job_title'] ?? '';
          }
          isLoading = false;
        });
      } else {
        showCustomToast(context, 'Error', response.message);
        setState(() => isLoading = false);
      }
    } catch (e) {
      showCustomToast(context, 'Error', 'Failed to load applicants');
      setState(() => isLoading = false);
    }
  }

  String _getInitials(String firstName, String lastName) {
    return '${firstName.isNotEmpty ? firstName[0].toUpperCase() : ''}${lastName.isNotEmpty ? lastName[0].toUpperCase() : ''}';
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
      default:
        return Colors.grey[600]!;
    }
  }

  Color getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xFFFF6B35).withOpacity(0.1);
      case 'hired':
        return Colors.green.withOpacity(0.1);
      case 'shortlisted':
        return Colors.blue.withOpacity(0.1);
      case 'reviewed':
        return Colors.grey[400]!.withOpacity(0.1);
      default:
        return Colors.grey[400]!.withOpacity(0.1);
    }
  }

  void _onTabChanged(String tab) {
    setState(() => selectedTab = tab);
    String? statusFilter = tab == 'All' ? null : tab;
    _loadApplicants(status: statusFilter);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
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
                      child: Column(
                        children: [
                          Text(
                            'Applicants',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          if (jobTitle.isNotEmpty)
                            Text(
                              jobTitle,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 24),
                ],
              ),
            ),

            SizedBox(height: 32),

            // Tab bar
            Container(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: tabs.length,
                itemBuilder: (context, index) {
                  String tab = tabs[index];
                  String displayName = tabDisplayNames[tab] ?? tab;
                  bool isSelected = selectedTab == tab;

                  return GestureDetector(
                    onTap: () => _onTabChanged(tab),
                    child: Container(
                      margin: EdgeInsets.only(right: 16),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Color.fromARGB(98, 255, 107, 53)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Center(
                        child: Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.black : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 24),

            // Content
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFF6B35),
                      ),
                    )
                  : applicants.isEmpty
                  ? _buildEmptyState()
                  : _buildApplicantsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/icons/empty.svg', width: 120, height: 120),
            SizedBox(height: 24),
            Text(
              'No Applicant listed',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Applicants that apply for the job will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicantsList() {
    return RefreshIndicator(
      onRefresh: () =>
          _loadApplicants(status: selectedTab == 'All' ? null : selectedTab),
      color: Color(0xFFFF6B35),
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: applicants.map((applicant) {
                String name = applicant['name'] ?? '';
                // String lastName = applicant['last_name'] ?? '';
                String fullName = name.trim();
                String initials = _getInitials(name, '');

                return GestureDetector(
                  onTap: () {
                    // print(applicant);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ApplicantDetailsScreen(
                          applicationId:
                              applicant['application_id']!?.toString() ?? '',
                          applicantData: applicant,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border:
                          applicants.indexOf(applicant) != applicants.length - 1
                          ? Border(
                              bottom: BorderSide(
                                color: Colors.grey[200]!,
                                width: 1,
                              ),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        // Avatar
                  Container(
  width: 48,
  height: 48,
  decoration: BoxDecoration(
    color: Colors.grey[300],
    shape: BoxShape.circle,
  ),
  child: ClipOval(
    child: GestureDetector(
      onTap: () {
        if (applicant['profile'] != null && applicant['profile'].toString().isNotEmpty) {
          showDialog(
            context: context,
            builder: (context) => Dialog(
              backgroundColor: Colors.transparent,
              child: Stack(
                children: [
                  Center(
                    child: InteractiveViewer(
                      child: Image.network(
                        applicant['profile'].toString().startsWith('http')
                            ? applicant['profile']
                            : 'https://hiali.getseesail.com/${applicant['profile']}',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },
      child: applicant['profile'] != null && applicant['profile'].toString().isNotEmpty
          ? Image.network(
              applicant['profile'].toString().startsWith('http')
                  ? applicant['profile']
                  : 'https://hiali.getseesail.com/${applicant['profile']}',
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                );
              },
            )
          : Center(
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ),
    ),
  ),
),
                        SizedBox(width: 16),

                        // Name and Email
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fullName.isNotEmpty
                                    ? fullName
                                    : applicant['username'] ?? 'Unknown',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                applicant['email'] ?? '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              if (applicant['phone'] != null)
                                Text(
                                  applicant['phone'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // Status
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: getStatusBackgroundColor(
                              applicant['status'] ?? '',
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            (applicant['status'] ?? '')
                                        .toString()
                                        .toLowerCase() ==
                                    'pending'
                                ? 'Pending'
                                : (applicant['status'] ?? '')
                                          .toString()
                                          .toLowerCase() ==
                                      'reviewed'
                                ? 'Reviewed'
                                : (applicant['status'] ?? '')
                                          .toString()
                                          .toLowerCase() ==
                                      'shortlisted'
                                ? 'Shortlisted'
                                : (applicant['status'] ?? '')
                                          .toString()
                                          .toLowerCase() ==
                                      'hired'
                                ? 'Hired'
                                : applicant['status'] ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: getStatusColor(applicant['status'] ?? ''),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
