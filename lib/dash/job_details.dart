import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hiali/dash/components/job_stack.dart';
import 'package:hiali/dash/reviews.dart';
import 'package:hiali/helpers/api_helper.dart';
import 'package:hiali/helpers/toastr.dart';
import 'package:share_plus/share_plus.dart';

class JobDetailsScreen extends StatefulWidget {
  final JobCard job;
  final Function(JobCard job, bool isSaved)? onSave;

  const JobDetailsScreen({Key? key, required this.job, this.onSave})
    : super(key: key);

  @override
  _JobDetailsScreenState createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  late bool isSaved;
  bool isLoading = false;
  bool isSharing = false;
  late bool hasApplied;

  @override
  void initState() {
    super.initState();
    isSaved = widget.job.isSaved ?? false;
    hasApplied = widget.job.hasApplied ?? false;
    print('https://hiali.getseesail.com${widget.job.backgroundImage}');
  }

  Future<void> _shareJob() async {
    setState(() {
      isSharing = true;
    });

    try {
      final shareUrl = 'https://hiali.getseesail.com/share/${widget.job.id}';
      final shareText =
          '''
🚀 Check out this amazing job opportunity!

${widget.job.title}
🏢 ${widget.job.company}
💰 ${widget.job.salary}
📍 ${widget.job.location}

${widget.job.description ?? 'Great opportunity to join our team!'}

Apply now: $shareUrl

#Jobs #Career #Hiring
      ''';

      await Share.share(shareText);
    } catch (e) {
      showCustomToast(
        context,
        "Error",
        "Failed to share job. Please try again.",
      );
    } finally {
      setState(() {
        isSharing = false;
      });
    }
  }

  Future<void> _handleApply() async {
    if (widget.job.id == null) {
      showCustomToast(context, "Error", "Invalid job data");
      return;
    }

    if (hasApplied) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiHelper.post('/user/save-job', {
        'job_id': widget.job.id,
      });

      if (response.success) {
        setState(() {
          hasApplied = true;
          isSaved = true;
        });

        widget.onSave?.call(widget.job, true);

        showCustomToast(
          context,
          "Success",
          "Application submitted successfully!",
        );
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(
        context,
        "Error",
        "Failed to apply for job. Please try again.",
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showReviewDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ReviewDialog(jobId: widget.job.id!),
    );
  }


void _showProfileImageDialog(BuildContext context, String profileImage) {
  showDialog(
    context: context,
    barrierColor: Colors.black87,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20),
      child: Stack(
        children: [
          // Image
          Center(
            child: Hero(
              tag: 'profile_${widget.job.id}',
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width - 40,
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Image.network(
                      'https://hiali.getseesail.com/$profileImage',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.person,
                              size: 80,
                              color: Colors.grey[600],
                            ),
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFF6B35),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Close button
          Positioned(
            top: 40,
            right: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          
          // Instructions
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pinch to zoom',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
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

void _showCompanyImageDialog(BuildContext context, String backgroundImage) {
  showDialog(
    context: context,
    barrierColor: Colors.black87,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20),
      child: Stack(
        children: [
          Center(
            child: Hero(
              tag: 'company_${widget.job.id}',
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width - 40,
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Image.network(
                      'https://hiali.getseesail.com$backgroundImage',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          Positioned(
            top: 40,
            right: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: 24),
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
    final isHired = widget.job.applicationStatus?.toLowerCase() == 'hired';
    final isEnded = widget.job.applicationStatus?.toLowerCase() == 'end';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.arrow_back, size: 20),
                    ),
                  ),
                  GestureDetector(
                    onTap: isSharing ? null : _shareJob,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: isSharing
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.grey[600]!,
                                ),
                              ),
                            )
                          : SvgPicture.asset(
                              'assets/icons/export.svg',
                              width: 20,
                              height: 20,
                            ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Company Logo with Image Background
                    // Replace the Company Logo section with this:
Center(
  child: GestureDetector(
    onTap: () {
      if (widget.job.backgroundImage != null) {
        _showCompanyImageDialog(context, widget.job.backgroundImage!);
      }
    },
    child: Hero(
      tag: 'company_${widget.job.id}',
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          image: widget.job.backgroundImage != null 
            ? DecorationImage(
                image: NetworkImage('https://hiali.getseesail.com${widget.job.backgroundImage}'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.3),
                  BlendMode.darken,
                ),
              )
            : null,
          color: widget.job.backgroundImage == null ? Colors.grey[300] : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                widget.job.company.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (widget.job.backgroundImage != null)
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.zoom_in,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  ),
),
                    SizedBox(height: 16),

                    // Company Name
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.job.company,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (widget.job.isVerified == true) ...[
                            SizedBox(width: 4),
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Color(0xFF1DA1F2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 10,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: 8),

                    // Job Title
                    Center(
                      child: Text(
                        widget.job.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    SizedBox(height: 8),

                    // Salary
                    Center(
                      child: Text(
                        "${widget.job.salary} • ${widget.job.payment}",
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ),

                    SizedBox(height: 24),

                    // Tags and Location
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          ...widget.job.tags
                              .map(
                                (tag) => Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                SizedBox(width: 4),
                                Text(
                                  widget.job.location,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 40),

                    // About this role
                    Text(
                      'About this role',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    SizedBox(height: 16),

                    Text(
                      widget.job.description ??
                          'Join our dynamic team as a ${widget.job.title.toLowerCase()}. You\'ll be responsible for building scalable applications using modern development practices.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: 32),

                    // Job Requirements (if available)
                    if (widget.job.requirement != null) ...[
                      Text(
                        'Requirements',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),

                      SizedBox(height: 16),

                      Text(
                        widget.job.requirement!,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 32),
                    ],

                    // Posted By (if available)
                    // Posted By (if available)
                  if (widget.job.postedBy != null) ...[
  Text(
    'Posted by',
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: Colors.grey[700],
    ),
  ),
  
  SizedBox(height: 12),
  
  GestureDetector(
    onTap: () {
      if (widget.job.posterProfile != null) {
        _showProfileImageDialog(context, widget.job.posterProfile!);
      }
    },
    child: Row(
      children: [
        // Profile Picture
        Hero(
          tag: 'profile_${widget.job.id}',
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Color(0xFFFF6B35),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: widget.job.posterProfile != null
                ? Image.network(
                    'https://hiali.getseesail.com/${widget.job.posterProfile}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildDefaultProfileAvatar(widget.job.postedBy!);
                    },
                  )
                : _buildDefaultProfileAvatar(widget.job.postedBy!),
            ),
          ),
        ),
        
        SizedBox(width: 12),
        
        // Name and Click Hint
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.job.postedBy!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              if (widget.job.posterProfile != null)
                Text(
                  'Tap to view profile picture',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
            ],
          ),
        ),
        
        if (widget.job.posterProfile != null)
          Icon(
            Icons.zoom_in,
            color: Colors.grey[400],
            size: 20,
          ),
      ],
    ),
  ),
  
  SizedBox(height: 32),
],
                    // ADD THIS - View Reviews Button
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JobReviewsScreen(
                              jobId: widget.job.id!,
                              jobTitle: widget.job.title,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'View Reviews',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // Update Review Button (only for ended status)
                  if (isEnded) ...[
                    GestureDetector(
                      onTap: _showReviewDialog,
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            'Update Review',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]
                  // Slide to End Job Button (only for hired status)
                  else if (isHired) ...[
                    SlideToEndButton(onSlideComplete: _showReviewDialog),
                  ]
                  // Apply Button (for other statuses)
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: (hasApplied || isLoading)
                                ? null
                                : _handleApply,
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: hasApplied
                                    ? Colors.grey[300]
                                    : Color(0xFFFF6B35),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: isLoading
                                    ? SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                    : Text(
                                        hasApplied
                                            ? 'Applied'
                                            : 'Apply for job',
                                        style: TextStyle(
                                          color: hasApplied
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
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Slide to End Button Widget
class SlideToEndButton extends StatefulWidget {
  final VoidCallback onSlideComplete;

  const SlideToEndButton({Key? key, required this.onSlideComplete})
    : super(key: key);

  @override
  _SlideToEndButtonState createState() => _SlideToEndButtonState();
}

class _SlideToEndButtonState extends State<SlideToEndButton>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0;
  bool _isCompleted = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final containerWidth = constraints.maxWidth;
        final buttonWidth = 56.0;
        final maxDrag = containerWidth - buttonWidth - 8;

        return Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              // Progress background
              AnimatedContainer(
                duration: Duration(milliseconds: 200),
                width: _dragPosition + buttonWidth,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF8C42), Color(0xFFFFB366)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),

              // Text
              Center(
                child: AnimatedOpacity(
                  opacity: _isCompleted ? 0.0 : 1.0,
                  duration: Duration(milliseconds: 200),
                  child: Text(
                    'Slide to End Job',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),

              // Draggable button
              AnimatedPositioned(
                duration: Duration(milliseconds: 200),
                curve: Curves.easeOut,
                left: _dragPosition + 4,
                top: 4,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_isCompleted) return;

                    setState(() {
                      _dragPosition += details.delta.dx;
                      if (_dragPosition < 0) _dragPosition = 0;
                      if (_dragPosition > maxDrag) _dragPosition = maxDrag;
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_dragPosition >= maxDrag - 10) {
                      setState(() {
                        _isCompleted = true;
                        _dragPosition = maxDrag;
                      });
                      Future.delayed(Duration(milliseconds: 300), () {
                        widget.onSlideComplete();
                      });
                    } else {
                      setState(() {
                        _dragPosition = 0;
                      });
                    }
                  },
                  child: Container(
                    width: buttonWidth - 8,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isCompleted ? Icons.check : Icons.arrow_forward_ios,
                      color: Color(0xFFFF6B35),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Review Dialog
class ReviewDialog extends StatefulWidget {
  final int jobId;

  const ReviewDialog({Key? key, required this.jobId}) : super(key: key);

  @override
  _ReviewDialogState createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

 Future<void> _submitReview() async {
    if (_rating == 0) {
      showCustomToast(context, "Error", "Please select a rating");
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await ApiHelper.post('/user/addreview', {
        'jobid': widget.jobId,
        'rating': _rating,
        'comment': _commentController.text.trim(),
      });

      if (response.success) {
        Navigator.pop(context); // Close dialog
        Navigator.pop(context, 'end'); // Return 'end' status to SavedJobsScreen
        showCustomToast(context, "Success", "Review submitted successfully!");
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(
        context,
        "Error",
        "Failed to submit review. Please try again.",
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              'Rate Your Experience',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            SizedBox(height: 8),

            Text(
              'How was your experience with this job?',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 24),

            // Star Rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                  child: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    size: 40,
                    color: Colors.amber,
                  ),
                );
              }),
            ),

            SizedBox(height: 24),

            // Comment Field
            TextField(
              controller: _commentController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Share your experience...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFFFF6B35)),
                ),
              ),
            ),

            SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _isSubmitting ? null : () => Navigator.pop(context),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _isSubmitting ? null : _submitReview,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(0xFFFF6B35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: _isSubmitting
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Submit',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


Widget _buildDefaultProfileAvatar(String name) {
  return Container(
    color: Color(0xFFFF6B35).withOpacity(0.1),
    child: Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'U',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFFFF6B35),
        ),
      ),
    ),
  );
}
