import 'package:flutter/material.dart';
import 'package:hiali/auth/location.dart';
import 'package:hiali/helpers/helpers.dart';

class ExperienceLevel extends StatefulWidget {
  @override
  _ExperienceLevelState createState() => _ExperienceLevelState();
}

class _ExperienceLevelState extends State<ExperienceLevel> {
  String? selectedLevel;
  bool _isLoading = false;

  final List<String> experienceLevels = [
    'Entry-level',
    'Mid-level',
    'Senior-level',
    'Executive',
  ];

  Future<void> _submitExperienceLevel() async {
    if (selectedLevel == null) {
      showCustomToast(context, 'Error', 'Please select an experience level', isSuccess: false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiHelper.post('/experience-level', {
        'level': selectedLevel,
      });
      setState(() => _isLoading = false);
      if (response.success) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => LocationScreen()),
        );
      } else {
        showCustomToast(context, 'Error', response.message, isSuccess: false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      showCustomToast(context, 'Error', 'Failed to save experience level', isSuccess: false,);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 4,
              color: Color(0xFFF0F0F0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.70,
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
                    GestureDetector(
                      onTap: _isLoading ? null : () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: Color(0xFF1D1D1D),
                          size: 24,
                        ),
                      ),
                    ),
                    SizedBox(height: 40),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What\'s your experience\nlevel?',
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
                          'So we can match you with the right\nopportunities.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF737373),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 40),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildLevelCard(experienceLevels[0]),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: _buildLevelCard(experienceLevels[1]),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: _buildLevelCard(experienceLevels[2]),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildLevelCard(experienceLevels[3]),
                                ),
                                Expanded(child: SizedBox()),
                                Expanded(child: SizedBox()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading || selectedLevel == null
                                ? null
                                : _submitExperienceLevel,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: selectedLevel != null
                                  ? Color(0xFFFF7242)
                                  : Color(0xFFCCCCCC),
                              disabledBackgroundColor: Color(0xFFFF7242).withOpacity(0.6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(78),
                              ),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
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
                            onPressed: _isLoading
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => LocationScreen()),
                                    );
                                  },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Color(0xFFE0E0E0)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(78),
                              ),
                            ),
                            child: Text(
                              'Skip',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF737373),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 40),
                      ],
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

  Widget _buildLevelCard(String level) {
    final isSelected = selectedLevel == level;
    return GestureDetector(
      onTap: _isLoading
          ? null
          : () {
              setState(() {
                selectedLevel = isSelected ? null : level;
              });
            },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFFF7242).withOpacity(0.2) : Colors.white,
          border: isSelected ? null : Border.all(color: Color(0xFFE0E0E0)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          level,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isSelected ? Color(0xFFFF7242) : Color(0xFF1D1D1D),
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}