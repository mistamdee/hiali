import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hiali/dash/apply/contact.dart';
import 'package:hiali/dash/apply/layout.dart';
import 'package:hiali/dash/apply/review.dart';
import 'package:hiali/dash/apply/submit.dart';
import 'package:hiali/dash/apply/upload_cv.dart';
import 'package:hiali/dash/components/job_stack.dart';
import 'package:hiali/helpers/helpers.dart';

class JobApplicationScreen extends StatefulWidget {
  final JobCard job;

  const JobApplicationScreen({Key? key, required this.job}) : super(key: key);

  @override
  _JobApplicationScreenState createState() => _JobApplicationScreenState();
}

class _JobApplicationScreenState extends State<JobApplicationScreen> {
  int currentStep = 1;
  final int totalSteps = 3;
  Map<String, String> contactInfo = {};
  String? resumeFile;
  File? resumeFileObject;
  bool isSubmitting = false;

  void _nextStep() {
    // Dismiss keyboard first
    FocusScope.of(context).unfocus();
    
    if (currentStep < totalSteps) {
      setState(() {
        currentStep++;
      });
    } else {
      // Submit application
      _submitApplication();
    }
  }

  Future<void> _submitApplication() async {
    if (widget.job.id == null) {
      showCustomToast(context, "Error", "Invalid job data");
      return;
    }

    // Validate required fields
    if ((contactInfo['firstName'] == null || contactInfo['firstName']!.isEmpty) ||
        (contactInfo['lastName'] == null || contactInfo['lastName']!.isEmpty) ||
        (contactInfo['email'] == null || contactInfo['email']!.isEmpty) ||
        (contactInfo['phone'] == null || contactInfo['phone']!.isEmpty) ||
        resumeFileObject == null) {
      showCustomToast(context, "Error", "Please fill all required fields and upload resume");
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final response = await ApiHelper.postWithFile(
        '/user/apply-job',
        {
          'job_id': widget.job.id.toString(),
          'first_name': contactInfo['firstName']!,
          'last_name': contactInfo['lastName']!,
          'email': contactInfo['email']!,
          'phone': contactInfo['phone']!,
        },
        {
          'resume': resumeFileObject!.path,
        },
      );

      if (response.success) {
        // Navigate to success screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ApplicationSuccessScreen(
              jobTitle: widget.job.title.replaceAll('\n', ' '),
            ),
          ),
        );
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Network error. Please check your connection.");
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Widget _getCurrentStepContent() {
    switch (currentStep) {
      case 1:
        return ContactInfoForm(
          initialData: contactInfo, // Pass existing data
          onFormChanged: (data) {
            setState(() {
              contactInfo = data;
            });
          },
        );
      case 2:
        return ResumeUploadForm(
          initialFileName: resumeFile, // Pass existing file name
          initialFile: resumeFileObject, // Pass existing file
          onFileSelected: (fileName, fileObject) {
            setState(() {
              resumeFile = fileName;
              resumeFileObject = fileObject;
            });
          },
        );
      case 3:
        return ApplicationReviewForm(
          contactInfo: contactInfo,
          resumeFile: resumeFile,
          onEditContact: () {
            setState(() {
              currentStep = 1;
            });
          },
          onEditResume: () {
            setState(() {
              currentStep = 2;
            });
          },
        );
      default:
        return ContactInfoForm(
          initialData: contactInfo,
          onFormChanged: (data) {
            setState(() {
              contactInfo = data;
            });
          },
        );
    }
  }

  String _getStepTitle() {
    switch (currentStep) {
      case 1:
        return 'Add your contact information';
      case 2:
        return 'Upload your resume';
      case 3:
        return 'Review and submit';
      default:
        return 'Add your contact information';
    }
  }

  bool _canContinue() {
    print('Contact info: $contactInfo'); // Debug line
    switch (currentStep) {
      case 1:
        return contactInfo['firstName']?.isNotEmpty == true &&
               contactInfo['lastName']?.isNotEmpty == true &&
               contactInfo['email']?.isNotEmpty == true &&
               contactInfo['phone']?.isNotEmpty == true;
      case 2:
        return resumeFileObject != null;
      case 3:
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: MultiStepFormLayout(
        jobTitle: widget.job.title.replaceAll('\n', ' '),
        company: widget.job.company,
        currentStep: currentStep,
        totalSteps: totalSteps,
        formTitle: _getStepTitle(),
        continueButtonText: isSubmitting 
            ? 'Submitting...' 
            : (currentStep == totalSteps ? 'Submit Application' : 'Continue'),
        onContinue: (_canContinue() && !isSubmitting) ? _nextStep : null,
        child: _getCurrentStepContent(),
      ),
    );
  }
}