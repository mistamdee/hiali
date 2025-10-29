import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hiali/helpers/helpers.dart';

class VerifyAccountScreen extends StatefulWidget {
  @override
  _VerifyAccountScreenState createState() => _VerifyAccountScreenState();
}

class _VerifyAccountScreenState extends State<VerifyAccountScreen> {
  bool isGhanaCardSaved = false;
  bool isMomoSaved = false;
  bool isSelfieSaved = false;
  bool isSelfiePending = false;
  bool isSelfieDisapproved = false;
  bool isLoading = false;
  
  String? ghanaCardNumber;
  String? momoNumber;

  @override
  void initState() {
    super.initState();
    _checkSavedData();
  }

  void _checkSavedData() {
    // Check if user has saved data locally or fetch from API
    final user = CacheHelper.getUser();
    if (user != null && user['user'] != null) {
      setState(() {
        isGhanaCardSaved = user['user']['ghana_card'] != null;
        isMomoSaved = user['user']['momo_number'] != null;
        isSelfieSaved = user['user']['image'] != null && user['user']['is_verified'] == true;
        isSelfiePending = user['user']['image'] != null && user['user']['is_verified'] != true && user['user']['verification_status'] != 'disapproved';
        isSelfieDisapproved = user['user']['verification_status'] == 'disapproved';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Color(0xFFF8F9FA),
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
          'Verify your account',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D1D1D),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // Ghana card
              GestureDetector(
                onTap: (isGhanaCardSaved && !isSelfieDisapproved) ? () => _showEditDialog('Ghana Card', 'Enter your Ghana Card number', ghanaCardNumber ?? '', _editGhanaCard) : () => _showGhanaCardDialog(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12), 
                      topRight: Radius.circular(12)
                    ),
                    border: Border.all(color: Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Ghana card',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1D1D1D),
                            ),
                          ),
                          if (isGhanaCardSaved && !isSelfieDisapproved)
                            Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                      isGhanaCardSaved 
                        ? Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                             color: Color(0xFFF0FAF6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Verified',
                              style: TextStyle(
                                color: Color(0xFF008753),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Color(0xFF666666),
                          ),
                    ],
                  ),
                ),
              ),

              // Momo information
              GestureDetector(
                onTap: !isGhanaCardSaved ? null : (isMomoSaved && !isSelfieDisapproved) ? () => _showEditDialog('Mobile Money', 'Enter your mobile money number', momoNumber ?? '', _editMomo) : () => _showMomoDialog(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(
                    color: isGhanaCardSaved ? Colors.white : Colors.grey[100],
                    border: Border(
                      left: BorderSide(color: Color(0xFFE0E0E0)),
                      right: BorderSide(color: Color(0xFFE0E0E0)),
                      bottom: BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Momo information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: isGhanaCardSaved ? Color(0xFF1D1D1D) : Colors.grey,
                            ),
                          ),
                          if (isMomoSaved && !isSelfieDisapproved)
                            Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                      isMomoSaved 
                        ? Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                          color: Color(0xFFF0FAF6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Verified',
                              style: TextStyle(
                                color: Color(0xFF008753),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: isGhanaCardSaved ? Color(0xFF666666) : Colors.grey,
                          ),
                    ],
                  ),
                ),
              ),

              // Take selfie
              GestureDetector(
                onTap: (!isGhanaCardSaved || !isMomoSaved) ? null : () => _takeSelfie(),
                child: Container(
                  margin: EdgeInsets.only(bottom: 16),
                  padding: EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(
                    color: (isGhanaCardSaved && isMomoSaved) ? Colors.white : Colors.grey[100],
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(12), 
                      bottomRight: Radius.circular(12)
                    ),
                    border: Border.all(color: Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Take selfie',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: (isGhanaCardSaved && isMomoSaved) ? Color(0xFF1D1D1D) : Colors.grey,
                        ),
                      ),
                      isSelfieSaved 
                        ? Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Color(0xFFF0FAF6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Verified',
                              style: TextStyle(
                                color: Color(0xFF008753),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : isSelfiePending
                          ? Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Pending',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : isSelfieDisapproved
                            ? GestureDetector(
                                onTap: () => _showDisapprovalDialog(),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Disapproved',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.info_outline,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: (isGhanaCardSaved && isMomoSaved) ? Color(0xFF666666) : Colors.grey,
                              ),
                    ],
                  ),
                ),
              ),

              if (isLoading)
                Container(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGhanaCardDialog() {
    final TextEditingController controller = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Ghana Card Number',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Enter your Ghana Card number to verify your identity',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Enter your Ghana Card number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                keyboardType: TextInputType.text,
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _saveGhanaCard(controller.text),
                      child: Text('Save'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showMomoDialog() {
    final TextEditingController controller = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Mobile Money Number',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Enter your mobile money number for verification',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Enter your mobile money number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _saveMomo(controller.text),
                      child: Text('Save'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveGhanaCard(String number) async {
    if (number.trim().isEmpty) {
      _showErrorSnackBar('Please enter a valid Ghana Card number');
      return;
    }

    Navigator.pop(context); // Close dialog
    setState(() { isLoading = true; });

    try {
      final response = await ApiHelper.post('/user/save-card', {
        'number': number.trim(),
      });

      if (response.success) {
        setState(() {
          isGhanaCardSaved = true;
          ghanaCardNumber = number.trim();
        });
        
        // Update cached user data
        final user = CacheHelper.getUser();
        if (user != null) {
          user['user']['ghana_card'] = number.trim();
          await CacheHelper.saveUser(user);
        }
        
        _showSuccessSnackBar('Ghana Card saved successfully');
      } else {
        _showErrorSnackBar(response.message);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to save Ghana Card');
    } finally {
      setState(() { isLoading = false; });
    }
  }

  Future<void> _saveMomo(String number) async {
    if (number.trim().isEmpty) {
      _showErrorSnackBar('Please enter a valid mobile money number');
      return;
    }

    Navigator.pop(context); // Close dialog
    setState(() { isLoading = true; });

    try {
      final response = await ApiHelper.post('/user/save-momo', {
        'number': number.trim(),
      });

      if (response.success) {
        setState(() {
          isMomoSaved = true;
          momoNumber = number.trim();
        });
        
        // Update cached user data
        final user = CacheHelper.getUser();
        if (user != null) {
          user['user']['momo_number'] = number.trim();
          await CacheHelper.saveUser(user);
        }
        
        _showSuccessSnackBar('Mobile money number saved successfully');
      } else {
        _showErrorSnackBar(response.message);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to save mobile money number');
    } finally {
      setState(() { isLoading = false; });
    }
  }

  Future<void> _takeSelfie() async {
    final ImagePicker picker = ImagePicker();
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    _uploadSelfie(image);
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    _uploadSelfie(image);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _uploadSelfie(XFile image) async {
    setState(() { isLoading = true; });

    try {
      final response = await ApiHelper.postWithFile(
        '/user/save-selfie',
        {}, // No additional fields
        {'selfie': image.path},
      );

      if (response.success) {
        setState(() {
          isSelfiePending = true; // Set to pending first
        });
        
        // Update cached user data
        final user = CacheHelper.getUser();
        if (user != null) {
          user['user']['image'] = response.data['selfie_path'];
          await CacheHelper.saveUser(user);
        }
        
        _showSuccessSnackBar('Selfie uploaded successfully');
        
        // Trigger NIA validation
        await _performNiaValidation();
      } else {
        _showErrorSnackBar(response.message);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to upload selfie');
    } finally {
      setState(() { isLoading = false; });
    }
  }

  Future<void> _performNiaValidation() async {
    if (ghanaCardNumber == null) {
      _showErrorSnackBar('Ghana Card number not found');
      return;
    }

    setState(() { isLoading = true; });

    try {
      final response = await ApiHelper.post('/user/nia-validation', {
        'number': ghanaCardNumber,
        // The selfie is already uploaded, backend will use it
      });

      if (response.success) {
        setState(() {
          isSelfiePending = false; // Remove pending status
          isSelfieSaved = true;    // Set to saved
          isSelfieDisapproved = false;
        });
        
        // Update cached user data
        final user = CacheHelper.getUser();
        if (user != null) {
          user['user']['is_verified'] = true;
          user['user']['verification_status'] = 'verified';
          await CacheHelper.saveUser(user);
        }
        
        _showSuccessSnackBar('Identity verification completed successfully');
        
        // Show success dialog with full name if available
        if (response.data['full_name'] != null) {
          _showVerificationSuccessDialog(response.data['full_name']);
        }
      } else {
        setState(() {
          isSelfiePending = false; // Remove pending
          isSelfieDisapproved = true; // Set to disapproved
        });
        
        // Update cached user data
        final user = CacheHelper.getUser();
        if (user != null) {
          user['user']['verification_status'] = 'disapproved';
          await CacheHelper.saveUser(user);
        }
        
        _showErrorSnackBar('Identity verification failed');
      }
    } catch (e) {
      setState(() {
        isSelfiePending = false; // Remove pending
        isSelfieDisapproved = true; // Set to disapproved on error too
      });
      
      // Update cached user data
      final user = CacheHelper.getUser();
      if (user != null) {
        user['user']['verification_status'] = 'disapproved';
        await CacheHelper.saveUser(user);
      }
      
      _showErrorSnackBar('Identity verification failed');
    } finally {
      setState(() { isLoading = false; });
    }
  }

  void _showEditDialog(String title, String hint, String currentValue, Function(String) onSave) {
    final TextEditingController controller = TextEditingController(text: currentValue);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Edit $title',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Update your ${title.toLowerCase()}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                keyboardType: title.contains('Mobile') ? TextInputType.phone : TextInputType.text,
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => onSave(controller.text),
                      child: Text('Update'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _editGhanaCard(String number) {
    Navigator.pop(context); // Close edit dialog
    _saveGhanaCard(number);
  }

  void _editMomo(String number) {
    Navigator.pop(context); // Close edit dialog
    _saveMomo(number);
  }

  void _showDisapprovalDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 30),
              SizedBox(width: 10),
              Text('Verification Failed'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your identity verification was not successful.'),
              SizedBox(height: 10),
              Text(
                'Possible reasons:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('• Ghana Card number doesn\'t match'),
              Text('• Selfie image is not clear'),
              Text('• Face not properly visible'),
              Text('• Image quality is poor'),
              SizedBox(height: 10),
              Text(
                'Please update your details and try again.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _resetVerificationStatus();
              },
              child: Text('Update Details'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  void _resetVerificationStatus() {
    setState(() {
      isSelfieDisapproved = false;
      isSelfiePending = false;
      isSelfieSaved = false;
    });
    
    // Clear verification status in cache
    final user = CacheHelper.getUser();
    if (user != null) {
      user['user']['verification_status'] = null;
      user['user']['is_verified'] = false;
      CacheHelper.saveUser(user);
    }
  }

  void _showVerificationSuccessDialog(String fullName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 30),
              SizedBox(width: 10),
              Text('Verified'),
            ],
          ),
          content: Text('Identity verified successfully!\n\nName: $fullName'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to previous screen
              },
              child: Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }
}