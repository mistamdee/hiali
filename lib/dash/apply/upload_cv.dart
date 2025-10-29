import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

 
class ResumeUploadForm extends StatefulWidget {
  final Function(String?, File?)? onFileSelected;
  final String? initialFileName; // Add this
  final File? initialFile; // Add this
  
  const ResumeUploadForm({Key? key, this.onFileSelected, this.initialFileName, this.initialFile}) : super(key: key);

  @override
  _ResumeUploadFormState createState() => _ResumeUploadFormState();
}

class _ResumeUploadFormState extends State<ResumeUploadForm> {
  String? selectedFileName;
  File? selectedFile;
  bool isUploading = false;
  bool showProgress = false;
  bool uploadComplete = false;
  double uploadProgress = 0.0;

  @override
  void initState() {
    super.initState();
    
    // Set initial values if provided
    if (widget.initialFileName != null && widget.initialFile != null) {
      selectedFileName = widget.initialFileName;
      selectedFile = widget.initialFile;
      uploadComplete = true; // Show as completed
    }
  }

  Future<void> _pickFile() async {
    try {
      setState(() {
        isUploading = true;
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'rtf', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        String fileName = result.files.single.name;
        File file = File(result.files.single.path!);
        
        // Check file size (5MB max as per API)
        final fileSize = await file.length();
        if (fileSize > 5 * 1024 * 1024) { // 5MB in bytes
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('File size must be less than 5MB')),
          );
          setState(() {
            isUploading = false;
          });
          return;
        }
        
        setState(() {
          selectedFileName = fileName;
          selectedFile = file;
          showProgress = true;
          uploadProgress = 0.0;
          uploadComplete = false;
        });
        
        widget.onFileSelected?.call(selectedFileName, selectedFile);
        
        // Simulate upload progress
        _simulateUpload();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking file: $e')),
      );
    } finally {
      setState(() {
        isUploading = false;
      });
    }
  }

  void _simulateUpload() async {
    for (double progress = 0.1; progress <= 1.0; progress += 0.1) {
      await Future.delayed(Duration(milliseconds: 300));
      if (mounted && selectedFileName != null) {
        setState(() {
          uploadProgress = progress;
        });
      }
    }
    
    // Show success state after upload completes
    if (mounted) {
      setState(() {
        uploadComplete = true;
        showProgress = false;
      });
    }
  }

  void _removeFile() {
    setState(() {
      selectedFileName = null;
      selectedFile = null;
      showProgress = false;
      uploadProgress = 0.0;
      uploadComplete = false;
    });
    widget.onFileSelected?.call(null, null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Upload Area
        GestureDetector(
          onTap: selectedFileName == null ? _pickFile : null,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey[300]!,
                width: 2,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(12),
              color: selectedFileName != null ? Colors.grey[50] : Colors.grey[50],
            ),
            child: selectedFileName == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isUploading)
                        CircularProgressIndicator(
                          color: Color(0xFFFF6B35),
                        )
                      else ...[
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Click to upload',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFFFF6B35),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Accepted file types are PDF, DOCX, RTF or TXT',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  )
                : Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (showProgress) ...[
                          // File Icon with PDF Badge
                          Stack(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFF6B35),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'PDF',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          
                          // Upload Progress
                          Text(
                            '${(uploadProgress * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          
                          // Progress Bar
                          Container(
                            width: 120,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: uploadProgress,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Color(0xFFFF6B35),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                          
                          SizedBox(height: 16),
                          
                          // File Name
                          Text(
                            selectedFileName ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ] else if (uploadComplete) ...[
                          // Success state
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          
                          SizedBox(height: 24),
                          
                          // File Name
                          Text(
                            selectedFileName ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          
                          SizedBox(height: 16),
                          
                          // Clear Upload button
                          GestureDetector(
                            onTap: _removeFile,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  color: Colors.grey[600],
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Clear Upload',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
        
        if (selectedFileName == null) ...[
          SizedBox(height: 20),
          Text(
            'Maximum file size: 5MB',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ],
    );
  }
}