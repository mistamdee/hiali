import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:hiali/auth/worktype.dart';
import 'package:hiali/helpers/helpers.dart';

class Interests extends StatefulWidget {
  @override
  _InterestsState createState() => _InterestsState();
}

class _InterestsState extends State<Interests> {
  Set<int> selectedInterestIds = {};
  List<Map<String, dynamic>> interests = [];
  bool isLoading = true;
  bool isSubmitting = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    // Use a more stable approach for initial data loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fetchInterests();
      }
    });
  }

  Future<void> _fetchInterests() async {
    if (!mounted) return;
    
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await ApiHelper.get('/interests');
      
      if (!mounted) return;
      
      if (response.success && response.data != null) {
        setState(() {
          interests = List<Map<String, dynamic>>.from(response.data['interests']);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = response.message ?? 'Failed to load interests';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'Network error. Please check your connection.';
      });
    }
  }

  Future<void> _submitInterests() async {
    if (selectedInterestIds.isEmpty || isSubmitting || !mounted) return;

    try {
      setState(() {
        isSubmitting = true;
        errorMessage = null;
      });

      final response = await UserHelper.storeUserInterests(selectedInterestIds.toList());
      
      if (!mounted) return;
      
      if (response.success) {
        // Use pushReplacement to prevent going back to this screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => WorkType()),
        );
      } else {
        setState(() {
          isSubmitting = false;
          errorMessage = response.message ?? 'Failed to save interests';
        });
        if (mounted) {
          showCustomToast(context, 'Error', errorMessage!, isSuccess: false,);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isSubmitting = false;
        errorMessage = 'Failed to save interests. Please try again.';
      });
      showCustomToast(context, 'Error', errorMessage!, isSuccess: false,);
    }
  }

  void _toggleInterest(int interestId) {
    if (!mounted || isSubmitting) return;
    
    setState(() {
      if (selectedInterestIds.contains(interestId)) {
        selectedInterestIds.remove(interestId);
      } else {
        selectedInterestIds.add(interestId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Container(
              width: double.infinity,
              height: 4,
              color: Color(0xFFF0F0F0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.20,
                  height: 4,
                  color: Color(0xFFFF7242),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24),
                    // Back button
                    GestureDetector(
                      onTap: isSubmitting ? null : () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: isSubmitting ? Colors.grey : Color(0xFF1D1D1D),
                          size: 24,
                        ),
                      ),
                    ),
                    SizedBox(height: 40),
                    // Title and description
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What are you interested\nin the most?',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D1D1D),
                            letterSpacing: -0.64,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Choose the industries that match your\ninterests.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF737373),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 40),
                    // Content area
                    Expanded(
                      child: _buildContent(),
                    ),
                    // Buttons
                    _buildBottomButtons(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFF7242),
          strokeWidth: 2,
        ),
      );
    }

    if (errorMessage != null && interests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchInterests,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFF7242),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (interests.isEmpty) {
      return Center(
        child: Text(
          'No interests available',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
          ),
        ),
      );
    }

 return GridView.builder(
  padding: EdgeInsets.only(bottom: 20), // 👈 padding bottom
  physics: ClampingScrollPhysics(),
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    childAspectRatio: 2.5,
  ),
  itemCount: interests.length,
  itemBuilder: (context, index) {
    if (index >= interests.length) return SizedBox.shrink();
    return _buildInterestCard(interests[index]);
  },
);
  }

  Widget _buildInterestCard(Map<String, dynamic> interest) {
    final interestId = interest['id'];
    if (interestId == null) return SizedBox.shrink();
    
    final isSelected = selectedInterestIds.contains(interestId);
    
    return GestureDetector(
      onTap: isSubmitting ? null : () => _toggleInterest(interestId),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFFF7242).withOpacity(0.2) : Colors.white,
          border: isSelected ? null : Border.all(color: Color(0xFFE0E0E0)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
           
            SizedBox(width: 8),
            Expanded(
              child: Text(
                interest['title'] ?? interest['name'] ?? 'Unknown',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Color(0xFFFF7242) : Color(0xFF1D1D1D),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: (selectedInterestIds.isNotEmpty && !isSubmitting) ? _submitInterests : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: (selectedInterestIds.isNotEmpty && !isSubmitting)
                  ? Color(0xFFFF7242)
                  : Color(0xFFCCCCCC),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(78),
              ),
              elevation: 0,
            ),
            child: isSubmitting
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        SizedBox(height: 16),
        Container(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: isSubmitting ? null : () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => WorkType()),
              );
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: isSubmitting ? Colors.grey : Color(0xFFE0E0E0),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(78),
              ),
            ),
            child: Text(
              'Skip',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSubmitting ? Colors.grey : Color(0xFF737373),
              ),
            ),
          ),
        ),
        SizedBox(height: 40),
      ],
    );
  }

  @override
  void dispose() {
    // Clean up any resources
    super.dispose();
  }
}