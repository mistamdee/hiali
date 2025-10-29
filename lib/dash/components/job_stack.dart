import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:hiali/dash/job_details.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

class JobCardStack extends StatefulWidget {
  final List<JobCard> jobs;
  final Function(JobCard job, bool isLiked)? onSwipe;

  const JobCardStack({Key? key, required this.jobs, this.onSwipe})
    : super(key: key);

  @override
  _JobCardStackState createState() => _JobCardStackState();
}

class _JobCardStackState extends State<JobCardStack> {
  final CardSwiperController _controller = CardSwiperController();
  late List<JobCard> _jobs;
  int _swipedCount = 0;

  @override
  void initState() {
    super.initState();
    _jobs = List.from(widget.jobs);
  }

  @override
  void didUpdateWidget(JobCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jobs != widget.jobs) {
      setState(() {
        _jobs = List.from(widget.jobs);
        _swipedCount = 0;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    if (previousIndex < _jobs.length) {
      final job = _jobs[previousIndex];
      final isLiked = direction == CardSwiperDirection.left;

      widget.onSwipe?.call(job, isLiked);

      setState(() {
        _swipedCount++;
      });
    }
    return true;
  }

  void _onButtonSwipe(bool isLiked) {
    if (_swipedCount < _jobs.length) {
      if (isLiked) {
        _controller.swipe(CardSwiperDirection.left);
      } else {
        _controller.swipe(CardSwiperDirection.right);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_jobs.isEmpty) {
      return _buildEmptyState();
    }

    if (_swipedCount >= _jobs.length) {
      return _buildEmptyState();
    }

    return Stack(
      children: [
        CardSwiper(
          controller: _controller,
          cardsCount: _jobs.length,
          onSwipe: _onSwipe,
          numberOfCardsDisplayed: _jobs.length >= 3 ? 3 : _jobs.length,
          backCardOffset: const Offset(8, 8),
          isLoop: false,
          padding: const EdgeInsets.only(left: 4, right: 4, top: 0, bottom: 62),
          allowedSwipeDirection: const AllowedSwipeDirection.only(
            left: true,
            right: true,
          ),
          scale: 0.95,
          threshold: 50,
          maxAngle: 15,
          cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
            return JobCardWidget(job: _jobs[index]);
          },
        ),

        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => _onButtonSwipe(true),
                child: Container(
                  width: 67,
                  height: 67,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(11),
                    child: SvgPicture.asset('assets/icons/heart.svg'),
                  ),
                ),
              ),
              SizedBox(width: 76),
              GestureDetector(
                onTap: () => _onButtonSwipe(false),
                child: Container(
                  width: 67,
                  height: 67,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(11),
                    child: SvgPicture.asset('assets/icons/close.svg'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset('assets/icons/empty.svg', width: 120, height: 120),
          SizedBox(height: 24),
          Text(
            'No more jobs to show',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Check back later for new opportunities',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _jobs = List.from(widget.jobs);
                _swipedCount = 0;
              });
            },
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
    );
  }
}

class JobCardWidget extends StatelessWidget {
  final JobCard job;

  const JobCardWidget({Key? key, required this.job}) : super(key: key);

  void _shareJob(BuildContext context) async {
    try {
      final shareUrl = 'https://hiali.getseesail.com/share/${job.id}';
      final shareText = '''
🚀 Check out this amazing job opportunity!

${job.title}
🏢 ${job.company}
💰 ${job.salary}
📍 ${job.location}

Apply now: $shareUrl

#Jobs #Career #Hiring
      ''';
      
      await Share.share(shareText);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share job')),
      );
    }
  }

  Widget _buildImageSkeleton() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey[300],
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.3),
            Colors.black.withOpacity(0.7),
          ],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobDetailsScreen(job: job),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.grey[300],
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Solid background layer
              Positioned.fill(
                child: Container(
                  color: Colors.grey[300],
                ),
              ),
              
              if (job.backgroundImage != null)
                Positioned.fill(
                  child: Image.network(
                    'https://hiali.getseesail.com${job.backgroundImage}',
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      return _buildImageSkeleton();
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[400],
                        child: Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    },
                  ),
                ),

              if (job.backgroundImage != null)
                Positioned.fill(child: _buildGradientOverlay()),

              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: EdgeInsets.all(10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.gps_fixed, size: 16, color: Colors.black),
                                  SizedBox(width: 4),
                                  Text(
                                    job.location,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _shareJob(context),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: SvgPicture.asset('assets/icons/export.svg'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      
                      // Company name with profile picture
                      Row(
                        children: [
                          if (job.posterProfile != null)
                            Container(
                              margin: EdgeInsets.only(right: 8),
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: Color(0xFFFF6B35).withOpacity(0.2),
                                backgroundImage: NetworkImage(
                                  'https://hiali.getseesail.com/${job.posterProfile}',
                                ),
                                onBackgroundImageError: (_, __) {},
                              ),
                            ),
                          if (job.posterProfile == null && job.postedBy != null)
                            Container(
                              margin: EdgeInsets.only(right: 8),
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: job.backgroundImage != null 
                                  ? Colors.white.withOpacity(0.3)
                                  : Color(0xFFFF6B35).withOpacity(0.2),
                                child: Text(
                                  job.postedBy![0].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: job.backgroundImage != null 
                                      ? Colors.white
                                      : Color(0xFFFF6B35),
                                  ),
                                ),
                              ),
                            ),
                          Text(
                            job.company,
                            style: TextStyle(
                              color: job.backgroundImage != null ? Colors.white : Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (job.isVerified == true) ...[
                            SizedBox(width: 4),
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: Color(0xFF1DA1F2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                      
                      SizedBox(height: 8),
                      
                      Text(
                        job.title,
                        style: TextStyle(
                          color: job.backgroundImage != null ? Colors.white : Colors.black,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      
                      SizedBox(height: 16),

                      // Industry Badge
                      if (job.industry != null && job.industry!.isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: job.backgroundImage != null 
                              ? Colors.white.withOpacity(0.2)
                              : Color(0xFFFF6B35).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: job.backgroundImage != null 
                                ? Colors.white.withOpacity(0.3)
                                : Color(0xFFFF6B35).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.business_center,
                                size: 14,
                                color: job.backgroundImage != null 
                                  ? Colors.white.withOpacity(0.9)
                                  : Color(0xFFFF6B35),
                              ),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  job.industry!,
                                  style: TextStyle(
                                    color: job.backgroundImage != null 
                                      ? Colors.white.withOpacity(0.95)
                                      : Color(0xFFFF6B35),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 16),
                      
                      Text(
                        '${job.salary} - ${job.payment}',
                        style: TextStyle(
                          color: job.backgroundImage != null ? Colors.white : Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      
                      SizedBox(height: 24),
                      
                      Wrap(
                        spacing: 12,
                        children: job.tags
                            .map(
                              (tag) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      SizedBox(height: 38),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class JobCard {
  final int? id;
  final String company;
  final String title;
  final String payment;
  final String salary;
  final String location;
  final List<String> tags;
  final String? backgroundImage;
  final String? description;
  final String? industry;
  final String? requirement;
  final String? category;
  final String? postedBy;
  final String? posterProfile;
  bool? isSaved;
  bool? hasApplied;
  final String? applicationStatus;
  final bool? isVerified;

  JobCard({
    this.id,
    required this.company,
    required this.title,
    required this.payment,
    required this.salary,
    required this.location,
    required this.tags,
    this.backgroundImage,
    this.description,
    this.requirement,
    this.industry,
    this.category,
    this.postedBy,
    this.posterProfile,
    this.isSaved,
    this.hasApplied,
    this.applicationStatus,
    this.isVerified,
  });

  factory JobCard.fromJson(Map<String, dynamic> json, String? imagePath) {
    return JobCard(
      id: json['id'],
      company: json['company'],
      title: json['title'],
      payment: json['payment'],
      salary: json['salary'],
      location: json['location'],
      tags: List<String>.from(json['tags'] ?? []),
      backgroundImage: imagePath,
      description: json['description'],
      industry: json['industry'],
      requirement: json['requirement'],
      category: json['category'],
      postedBy: json['posted_by'],
      posterProfile: json['poster_profile'],
      isSaved: json['is_saved'],
      hasApplied: json['has_applied'],
      applicationStatus: json['application_status'],
      isVerified: json['verified'],
    );
  }
}