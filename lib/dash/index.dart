import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hiali/dash/components/job_stack.dart';
import 'package:hiali/dash/components/noti.dart';
import 'package:hiali/dash/search.dart';
import 'package:hiali/helpers/helpers.dart';

class Dash extends StatefulWidget {
  @override
  _DashState createState() => _DashState();
}

class _DashState extends State<Dash> {
  List<JobCard> jobs = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  Map<String, String>? _currentSearchParams;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs([Map<String, String>? searchParams]) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Build endpoint with search parameters
      String endpoint = '/user/jobs-feed';
      if (searchParams != null && searchParams.isNotEmpty) {
        List<String> queryParams = [];
        searchParams.forEach((key, value) {
          queryParams.add('$key=${Uri.encodeComponent(value)}');
        });
        endpoint += '?${queryParams.join('&')}';
      }

      final response = await ApiHelper.get(endpoint);
      
      if (response.success && response.data['jobs'] != null) {
        final List<dynamic> jobsData = response.data['jobs'];
        print(jobsData);

        
        setState(() {
          jobs = jobsData.map((job) => _mapJobToCard(job)).toList();
          _isLoading = false;
          _currentSearchParams = searchParams;
        });

        // Show search result toast
        if (searchParams != null && searchParams.isNotEmpty) {
          showCustomToast(context, "Search Results", 
            "Found ${jobs.length} job${jobs.length == 1 ? '' : 's'}");
        }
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
        _errorMessage = 'Failed to load jobs. Please check your connection. ${e.toString()}';
        _isLoading = false;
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
    backgroundImage: job['image'],
    description: job['description'],
    requirement: job['requirement'], 
    category: job['category'],
    industry: job['industry'],
    postedBy: job['posted_by'],
    posterProfile: job['poster_profile'],  // ADD THIS
    isSaved: job['is_saved'] ?? false,
    hasApplied: job['has_applied'] ?? false,
    isVerified: job['verified'] ?? false,
    applicationStatus: job['application_status'],
  );
}
  Future<void> _handleJobAction(JobCard job, bool isLiked) async {
    if (isLiked) {
      await _saveJob(job);
      print('${job.company} saved');
    } else {
      print('${job.company} rejected');
    }
  }

  Future<void> _saveJob(JobCard job) async {
    if (job.id == null) {
      showCustomToast(context, "Error", "Invalid job data");
      return;
    }

    try {
      final response = await ApiHelper.post('/user/save-job', {
        'job_id': job.id,
      });

      if (response.success) {
        showCustomToast(context, "Job Saved!", "Added to your saved jobs");
      } else {
        showCustomToast(context, "Save Failed", response.message);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to save job");
    }
  }

  void _handleSearch(Map<String, String> searchParams) {
    _loadJobs(searchParams);
  }

  void _clearSearch() {
    setState(() {
      _currentSearchParams = null;
    });
    _loadJobs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 32),
              _buildHeader(),
              if (_currentSearchParams != null) _buildSearchIndicator(),
              SizedBox(height: 24),
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

 Widget _buildHeader() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Find your\nperfect job',
            style: GoogleFonts.inter(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              height: 1.3,
            ),
          ),
        ],
      ),
      Row(
        children: [
     // Add this
          SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => SearchBottomSheet(
                  onSearch: _handleSearch,
                ),
              );
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.search, size: 24),
            ),
          ),
             NotificationBell(), 
        ],
      ),
    ],
  );
}
  Widget _buildSearchIndicator() {
    String searchText = '';
    if (_currentSearchParams!.containsKey('keyword')) {
      searchText = 'Searching for "${_currentSearchParams!['keyword']}"';
    }
    if (_currentSearchParams!.containsKey('location')) {
      searchText += searchText.isNotEmpty ? ' in ${_currentSearchParams!['location']}' 
        : 'Jobs in "${_currentSearchParams!['location']}"';
    }

    return Container(
      margin: EdgeInsets.only(top: 16),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Color(0xFFFF6B35).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFFFF6B35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search,
            size: 16,
            color: Color(0xFFFF6B35),
          ),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              searchText,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Color(0xFFFF6B35),
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: _clearSearch,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Color(0xFFFF6B35),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }
    
    if (_hasError) {
      return _buildErrorState();
    }
    
    if (jobs.isEmpty) {
      return _buildEmptyState();
    }
    
    return JobCardStack(
      jobs: jobs,
      onSwipe: _handleJobAction,
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Color(0xFFFF7242),
          ),
          SizedBox(height: 16),
          Text(
            _currentSearchParams != null ? 'Searching jobs...' : 'Finding jobs for you...',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Color(0xFF737373),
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
            color: Color(0xFF737373),
          ),
          SizedBox(height: 16),
          Text(
            'Oops! Something went wrong',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D1D1D),
            ),
          ),
          SizedBox(height: 8),
          Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Color(0xFF737373),
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _loadJobs(_currentSearchParams),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFF7242),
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
          SvgPicture.asset(
            'assets/icons/empty.svg',
            width: 120,
            height: 120,
          ),
          SizedBox(height: 16),
          Text(
            _currentSearchParams != null ? 'No matching jobs found' : 'No jobs available right now',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D1D1D),
            ),
          ),
          SizedBox(height: 8),
          Text(
            _currentSearchParams != null 
              ? 'Try adjusting your search criteria'
              : 'Check back later for new opportunities',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Color(0xFF737373),
            ),
          ),
          SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_currentSearchParams != null) ...[
                ElevatedButton(
                  onPressed: _clearSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Clear Search',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                SizedBox(width: 12),
              ],
              ElevatedButton(
                onPressed: () => _loadJobs(_currentSearchParams),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF7242),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Refresh',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}