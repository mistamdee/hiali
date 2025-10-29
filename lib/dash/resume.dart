import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:file_picker/file_picker.dart';

class ResumeScreen extends StatefulWidget {
  @override
  _ResumeScreenState createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  List<Map<String, dynamic>> resumes = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadResumes();
  }

  void _loadResumes() async {
    setState(() => _isLoading = true);
    
    try {
      final response = await ApiHelper.get('/user/user-pdfs');
      
      if (response.success) {
        setState(() {
          resumes = List<Map<String, dynamic>>.from(response.data['pdfs'] ?? []);
        });
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to load resumes");
    }
    
    setState(() => _isLoading = false);
  }

  void _addResume() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        setState(() => _isLoading = true);
        
        final response = await ApiHelper.postWithFile(
          '/user/upload-pdf',
          {},
          {'file': result.files.single.path!},
        );

        if (response.success) {
          showCustomToast(context, "Success", "Resume uploaded successfully");
          _loadResumes();
        } else {
          showCustomToast(context, "Error", response.message);
        }
        
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      showCustomToast(context, "Error", "Failed to upload resume");
    }
  }

  void _setAsDefault(Map<String, dynamic> resume) async {
    try {
      final response = await ApiHelper.post('/user/set-default-pdf', {
        'pdf_id': resume['id'],
      });

      if (response.success) {
        showCustomToast(context, "Success", "Default resume updated");
        _loadResumes();
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to set default resume");
    }
  }

  void _showResumeOptions(Map<String, dynamic> resume) {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if ((resume['default'] ?? 0) != 1)
              ListTile(
                leading: Icon(Icons.star, color: Color(0xFFFF7242)),
                title: Text('Set as Default'),
                onTap: () {
                  Navigator.pop(context);
                  _setAsDefault(resume);
                },
              ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Delete Resume', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deleteResume(resume);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _deleteResume(Map<String, dynamic> resume) async {
    try {
      final response = await ApiHelper.post('/user/delete-pdf', {
        'pdf_id': resume['id'],
      });

      if (response.success) {
        setState(() {
          resumes.removeWhere((r) => r['id'] == resume['id']);
        });
        showCustomToast(context, "Success", "Resume deleted successfully");
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to delete resume");
    }
  }

  void _tellUsAboutYou() {
    final user = CacheHelper.getUser();
    final existingAbout = user?['user']?['about'];
    
    final TextEditingController aboutController = TextEditingController(
      text: existingAbout ?? '',
    );
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              existingAbout != null ? 'Update About You' : 'Tell us about you',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D1D1D),
              ),
            ),
            content: Container(
              width: double.maxFinite,
              height: 200,
              child: TextField(
                controller: aboutController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: existingAbout != null 
                      ? 'Update your information...'
                      : 'Write about your experience, skills, and what makes you unique...',
                  hintStyle: TextStyle(color: Color(0xFFCCCCCC)),
                  filled: true,
                  fillColor: Color(0xFFF9F9F9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFFF7242)),
                  ),
                  contentPadding: EdgeInsets.all(16),
                ),
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Color(0xFF737373),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: isSubmitting ? null : () async {
                  if (aboutController.text.trim().isEmpty) {
                    showCustomToast(context, "Error", "Please write something about yourself");
                    return;
                  }

                  setDialogState(() {
                    isSubmitting = true;
                  });

                  try {
                    final response = await ApiHelper.post('/user/update-about', {
                      'about': aboutController.text.trim(),
                    });

                    if (response.success) {
                      Navigator.pop(context);
                      showCustomToast(context, "Success", "Profile updated successfully");
                    } else {
                      showCustomToast(context, "Error", response.message);
                    }
                  } catch (e) {
                    showCustomToast(context, "Error", "Failed to update profile");
                  }

                  setDialogState(() {
                    isSubmitting = false;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSubmitting ? Colors.grey[300] : Color(0xFFFF7242),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isSubmitting
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Update',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          );
        },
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
            SvgPicture.asset(
              'assets/icons/empty.svg',
              width: 120,
              height: 120,
            ),
            SizedBox(height: 24),
            Text(
              'No PDF added yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Attach a resume or tell us about you',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF737373),
              ),
            ),
            SizedBox(height: 24),
            GestureDetector(
              onTap: _addResume,
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFFF7242), width: 2),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.upload_file,
                        color: Color(0xFFFF7242),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Upload your resume',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF7242),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: _tellUsAboutYou,
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  color: Color(0xFFFF7242),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'Tell us about you',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  @override
  Widget build(BuildContext context) {
    // Sort resumes to show default first
    List<Map<String, dynamic>> sortedResumes = [...resumes];
    sortedResumes.sort((a, b) => (b['default'] ?? 0) == 1 ? 1 : -1);
    print(sortedResumes);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(8),
            child: Icon(
              Icons.arrow_back,
              color: Color(0xFF1D1D1D),
              size: 24,
            ),
          ),
        ),
        title: Text(
          'Resume',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D1D1D),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _addResume,
            icon: Icon(
              Icons.add,
              color: Color(0xFF1D1D1D),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFFFF7242)))
          : Column(
              children: [
                Expanded(
                  child: resumes.length == 0
                    ? _buildEmptyState()
                    : Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            SizedBox(height: 20),
                            
                            // Resume list
                            ...sortedResumes.map((resume) => Container(
                              margin: EdgeInsets.only(bottom: 16),
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: (resume['default'] ?? 0) == 1 
                                    ? Color(0xFFFF7242) 
                                    : Color(0xFFE0E0E0),
                                  width: (resume['default'] ?? 0) == 1 ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // PDF icon
                                  SvgPicture.asset(
                                    'assets/icons/pdf.svg',
                                    width: 40,
                                    height: 40,
                                  ),
                                  
                                  SizedBox(width: 12),
                                  
                                  // File info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Filename',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF737373),
                                              ),
                                            ),
                                            if ((resume['default'] ?? 0) == 1) ...[
                                              SizedBox(width: 8),
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Color(0xFFFF7242),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  'DEFAULT',
                                                  style: TextStyle(
                                                    fontSize: 8,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          resume['file']?.split('/').last ?? 'Resume',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF1D1D1D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Menu icon
                                  GestureDetector(
                                    onTap: () => _showResumeOptions(resume),
                                    child: Icon(
                                      Icons.more_horiz,
                                      color: Color(0xFF737373),
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                            )).toList(),
                          ],
                        ),
                      ),
                ),
                
                // Show "Tell us about you" button at bottom only when resumes exist
                if (resumes.length > 0)
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: GestureDetector(
                      onTap: _tellUsAboutYou,
                      child: Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Color(0xFFFF7242),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Tell us about you',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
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
}