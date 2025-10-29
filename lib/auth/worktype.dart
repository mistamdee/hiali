import 'package:flutter/material.dart';
import 'package:hiali/auth/experience_level.dart';
import 'package:hiali/helpers/helpers.dart';

class WorkType extends StatefulWidget {
  @override
  _WorkTypeState createState() => _WorkTypeState();
}

class _WorkTypeState extends State<WorkType> {
  Set<String> selectedWorkTypes = {};
  bool _isLoading = false;

  final List<String> workTypes = [
    'Full-time',
    'Part-time',
    'Remote',
    'Hybrid',
    'Internship',
    'Freelance',
  ];

  Future<void> _submitWorkTypes() async {
    if (selectedWorkTypes.isEmpty) {
      showCustomToast(context, 'Error', 'Please select at least one work type');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiHelper.post('/job-suits', {
        'types': selectedWorkTypes.toList(),
      });
      setState(() => _isLoading = false);
      if (response.success) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ExperienceLevel()),
        );
      } else {
        showCustomToast(context, 'Error', response.message);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      showCustomToast(context, 'Error', 'Failed to save work types');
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
                  width: MediaQuery.of(context).size.width * 0.40,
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
                          'What type of work suits\nyou best?',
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
                          'Pick the job formats you prefer.',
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
                            for (int i = 0; i < workTypes.length; i += 3)
                              Padding(
                                padding: EdgeInsets.only(bottom: 16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildWorkTypeCard(workTypes[i]),
                                    ),
                                    if (i + 1 < workTypes.length) ...[
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: _buildWorkTypeCard(workTypes[i + 1]),
                                      ),
                                    ] else
                                      Expanded(child: SizedBox()),
                                    if (i + 2 < workTypes.length) ...[
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: _buildWorkTypeCard(workTypes[i + 2]),
                                      ),
                                    ] else
                                      Expanded(child: SizedBox()),
                                  ],
                                ),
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
                            onPressed: _isLoading || selectedWorkTypes.isEmpty
                                ? null
                                : _submitWorkTypes,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: selectedWorkTypes.isNotEmpty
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
                                      MaterialPageRoute(
                                          builder: (context) => ExperienceLevel()),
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

  Widget _buildWorkTypeCard(String workType) {
    final isSelected = selectedWorkTypes.contains(workType);
    return GestureDetector(
      onTap: _isLoading
          ? null
          : () {
              setState(() {
                if (isSelected) {
                  selectedWorkTypes.remove(workType);
                } else {
                  selectedWorkTypes.add(workType);
                }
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
          workType,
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