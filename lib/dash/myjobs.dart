import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hiali/dash/myjobdetails.dart';
import 'package:hiali/dash/newjob.dart';
import 'package:hiali/dash/editjob.dart';
import 'package:hiali/helpers/helpers.dart';

class MyJobsScreen extends StatefulWidget {
  @override
  _MyJobsScreenState createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends State<MyJobsScreen> {
  List<Map<String, dynamic>> postedJobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchJobsWithStats();
  }

  Future<void> _fetchJobsWithStats() async {
    try {
      setState(() => isLoading = true);
      
      final response = await ApiHelper.get('/user/jobs-with-stats');
      
      if (response.success && response.data != null) {
        setState(() {
          postedJobs = List<Map<String, dynamic>>.from(response.data['jobs'] ?? []);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showCustomToast(context, 'Error', response.message);
      }
    } catch (e) {
      setState(() => isLoading = false);
      showCustomToast(context, 'Error', 'Failed to load jobs');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              
             // Header with title and add button
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start, // Add this line
      children: [
        Text(
          'Posted',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Text(
          "My posted job(s) and their status",
          style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18),
        ),
      ],
    ),
    GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PostNewJobScreen(),
          ),
        );
        // Refresh if job was posted
        if (result == true) {
          _fetchJobsWithStats();
        }
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Color(0xFFFF6B35),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          Icons.add,
          color: Colors.white,
          size: 24,
        ),
      ),
    ),
  ],
),
              SizedBox(height: 32),
              
              // Content
              Expanded(
                child: isLoading
                    ? _buildLoadingState()
                    : postedJobs.isEmpty 
                        ? _buildEmptyState() 
                        : _buildJobsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF6B35)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/icons/empty.svg',
            width: 120,
            height: 120,
          ),
          SizedBox(height: 24),
          Text(
            'No recent job',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Any job you posted will appear here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 40),
          
          // Post a new job button
          GestureDetector(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PostNewJobScreen(),
                ),
              );
              if (result == true) {
                _fetchJobsWithStats();
              }
            },
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: Color(0xFFFF6B35),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Center(
                child: Text(
                  'Post a new job',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsList() {
    return RefreshIndicator(
      onRefresh: _fetchJobsWithStats,
      color: Color(0xFFFF6B35),
      child: ListView.builder(
        itemCount: postedJobs.length,
        itemBuilder: (context, index) {
          final job = postedJobs[index];
          return Container(
            margin: EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top content with padding
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with title, company and edit icon
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job['title'] ?? 'No Title',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  job['category_name'] ?? 'Unknown Category',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditJobScreen(jobData: job),
                                ),
                              );
                              // Refresh if job was updated
                              if (result == true) {
                                _fetchJobsWithStats();
                              }
                            },
                            child: Icon(
                              Icons.edit_outlined,
                              color: Colors.grey[600],
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 24),
                      
                      // Stats Row with real data
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${job['pending_count'] ?? 0}',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Pending',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${job['shortlisted_count'] ?? 0}',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Shortlisted',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${job['hired_count'] ?? 0}',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Hired',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Applicants Row with real data
                GestureDetector(
                  onTap: () {
                    
                    Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ApplicantsScreen(
      jobId: job['id'].toString(),
      jobTitle: job['title'] ?? 'No Title',
    ),
  ),
);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${job['total_applicants'] ?? 0} Applicants',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFFFF6B35),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: Color(0xFFFF6B35),
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}