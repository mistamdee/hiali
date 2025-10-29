import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hiali/dash/apply/main.dart';
import 'package:hiali/dash/job_details.dart';
import 'package:hiali/dash/components/job_stack.dart';
import 'package:hiali/helpers/helpers.dart';

class SavedJobsScreen extends StatefulWidget {
  @override
  _SavedJobsScreenState createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> with RouteAware {
  List<JobCard> savedJobs = [];
  bool isLoading = true;
  String? error;
  Set<int> deletingJobs = {};

  // Gradient options for job cards
  final List<List<Color>> gradientOptions = [
    [Color(0xFF4A90E2), Color(0xFFFF6B35)],
    [Color(0xFF667eea), Color(0xFF764ba2)],
    [Color(0xFFf093fb), Color(0xFFf5576c)],
    [Color(0xFF4facfe), Color(0xFF00f2fe)],
    [Color(0xFFa8edea), Color(0xFFfed6e3)],
    [Color(0xFFffecd2), Color(0xFFfcb69f)],
  ];

  @override
  void initState() {
    super.initState();
    _fetchSavedJobs();
  }

  @override
  void didPopNext() {
    // This will be called when returning from another screen
    _fetchSavedJobs();
  }

  Future<void> _fetchSavedJobs() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await ApiHelper.get('/user/saved-jobs');

      if (response.success) {
        final List<dynamic> jobsData = response.data['saved_jobs'] ?? [];

        setState(() {
          savedJobs = jobsData.map((job) => _mapJobToCard(job)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          error = response.message;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Failed to load saved jobs';
        isLoading = false;
      });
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
      backgroundImage:
          job['image'], // Use image from server instead of gradientColors
      description: job['description'],
      requirement: job['requirement'],
      category: job['category'],
      postedBy: job['posted_by'],
      isSaved: job['is_saved'] ?? true,
      hasApplied: job['has_applied'] ?? false,
      applicationStatus: job['application_status'],
      isVerified: job['verified'] ?? false,

    );
  }

  Future<void> _removeJob(int index, int jobId) async {
    if (deletingJobs.contains(jobId)) return;

    setState(() {
      deletingJobs.add(jobId);
    });

    try {
      final response = await ApiHelper.post('/user/delete-saved-job', {
        'job_id': jobId,
      });

      if (response.success) {
        if (mounted) {
          setState(() {
            savedJobs.removeAt(index);
            deletingJobs.remove(jobId);
          });
          showCustomToast(context, 'Success', 'Job removed from saved');
        }
      } else {
        if (mounted) {
          setState(() {
            deletingJobs.remove(jobId);
          });
          showCustomToast(context, 'Error', response.message);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          deletingJobs.remove(jobId);
        });
        showCustomToast(context, 'Error', 'Failed to remove job');
      }
    }
  }

  void _handleJobSaveUpdate(JobCard job, bool isSaved) {
    // If job is unsaved from details screen, remove it from this list
    if (!isSaved) {
      setState(() {
        savedJobs.removeWhere((savedJob) => savedJob.id == job.id);
      });
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'reviewed':
        return Colors.blue;
      case 'shortlisted':
        return Colors.green;
      case 'hired':
        return Colors.green[700]!;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Icons.access_time;
      case 'reviewed':
        return Icons.visibility;
      case 'shortlisted':
        return Icons.star;
      case 'hired':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusText(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'Pending Review';
      case 'reviewed':
        return 'Under Review';
      case 'shortlisted':
        return 'Shortlisted';
      case 'hired':
        return 'Hired';
      case 'rejected':
        return 'Rejected';
      case 'end':
        return 'Ended';
      default:
        return 'Applied';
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
              SizedBox(height: 12),

              // Header
              Text(
                isLoading
                    ? 'Applied'
                    : savedJobs.isEmpty
                    ? 'Applied'
                    : 'Applied (${savedJobs.length})',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              Text(
                "Applied job(s) and their status",
                style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18),
              ),
              SizedBox(height: 32),

              // Content
              Expanded(
                child: SizedBox.expand(
                  child: isLoading
                      ? _buildLoadingState()
                      : error != null
                      ? _buildErrorState()
                      : savedJobs.isEmpty
                      ? _buildEmptyState()
                      : _buildJobsList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)));
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
          SizedBox(height: 16),
          Text(
            'Error',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            error ?? 'Something went wrong',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchSavedJobs,
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFFF6B35)),
            child: Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

Widget _buildEmptyState() {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/icons/empty.svg', width: 120, height: 120),
        SizedBox(height: 24),
        Text(
          'No applied jobs',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Any job you saved will appear here',
          style: TextStyle(fontSize: 14, color: Colors.grey[500]),
        ),
        SizedBox(height: 16),
        ElevatedButton(
          onPressed: _fetchSavedJobs,
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFFF6B35)),
          child: Text('Refresh', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
  Widget _buildJobsList() {
    return RefreshIndicator(
      color: Color(0xFFFF6B35),

      onRefresh: _fetchSavedJobs,
      child: ListView.builder(
        itemCount: savedJobs.length,

        itemBuilder: (context, index) {
          final job = savedJobs[index];
          final jobId = job.id ?? 0;
          final isDeleting = deletingJobs.contains(jobId);

          return Container(
            margin: EdgeInsets.only(bottom: 16),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with company logo and title
                GestureDetector(
                   onTap: () async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JobDetailsScreen(
          job: job,
          onSave: _handleJobSaveUpdate,
        ),
      ),
    );
    
    // If status changed to 'end', refresh the list
    if (result == 'end') {
      _fetchSavedJobs();
    }
  },
                  child: Row(
                    children: [
                      // Company Logo with gradient
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          image: job.backgroundImage != null
                              ? DecorationImage(
                                  image: NetworkImage(
                                    'https://hiali.getseesail.com${job.backgroundImage}',
                                  ),
                                  fit: BoxFit.cover,
                                  colorFilter: ColorFilter.mode(
                                    Colors.black.withOpacity(0.3),
                                    BlendMode.darken,
                                  ),
                                )
                              : null,
                          color: job.backgroundImage == null
                              ? Colors.grey[300]
                              : null,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            job.company.substring(0, 1).toUpperCase(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),

                      // Job Title and Company
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              job.company,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                // Salary and Location
                Text(
                  '${job.salary} • ${job.location}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 12),

                // Tags
                Wrap(
                  spacing: 8,
                  children: job.tags
                      .take(3)
                      .map(
                        (tag) => Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),

                SizedBox(height: 20),

                // Application Status Badge (if applied)
                if (job.hasApplied == true) ...[
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(job.applicationStatus),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(job.applicationStatus),
                          size: 14,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          _getStatusText(job.applicationStatus),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                ],

                // Action Buttons
                Row(
                  children: [
                    // Apply Button
                    Expanded(
                      child: GestureDetector(
                        onTap: (isDeleting || job.hasApplied == true)
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        JobApplicationScreen(job: job),
                                  ),
                                );
                              },
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: (isDeleting || job.hasApplied == true)
                                ? Colors.grey[300]
                                : Color(0xFFFF6B35),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              job.hasApplied == true
                                  ? 'Applied'
                                  : 'Apply for job',
                              style: TextStyle(
                                color: (isDeleting || job.hasApplied == true)
                                    ? Colors.grey[600]
                                    : Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 12),
                    job.hasApplied == true
                        ? SizedBox.shrink()
                        :
                          // Delete Button with Loader
                          GestureDetector(
                            onTap: isDeleting
                                ? null
                                : () => _removeJob(index, jobId),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Center(
                                child: isDeleting
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.red[500],
                                        ),
                                      )
                                    : Icon(
                                        Icons.delete_outline,
                                        color: Colors.red[500],
                                        size: 20,
                                      ),
                              ),
                            ),
                          ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
