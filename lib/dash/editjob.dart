import 'package:flutter/material.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';

class EditJobScreen extends StatefulWidget {
  final Map<String, dynamic> jobData;
  
  const EditJobScreen({Key? key, required this.jobData}) : super(key: key);
  
  @override
  _EditJobScreenState createState() => _EditJobScreenState();
}

class _EditJobScreenState extends State<EditJobScreen> {
  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _jobDescriptionController = TextEditingController();
  final TextEditingController _jobRequirementController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  
  String selectedExperience = 'Senior';
  String selectedJobType = 'Full-time';
  String selectedPaymentType = "Hourly";
  String selectedWorkFit = 'Remote';
  String selectedPostingType = 'Personal';
  String selectedLocation = 'Ghana';
  int selectedCategory = 1;
  int jobId = 0;
  bool isSubmitting = false;

  List<Map<String, dynamic>> categories = [];
  final String googleApiKey = "AIzaSyDTqJJp1AdzBGOWXb3-lhUYRlg9QIO8kDw";

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _populateJobData();
  }

  void _populateJobData() {
    jobId = widget.jobData['id'] ?? 0;
    
    _jobTitleController.text = widget.jobData['title'] ?? '';
    _companyController.text = widget.jobData['company'] ?? '';
    _salaryController.text = widget.jobData['salary'] ?? '';
    _jobDescriptionController.text = widget.jobData['description'] ?? '';
    _jobRequirementController.text = widget.jobData['requirement'] ?? '';
    
    selectedExperience = _capitalizeFirst(widget.jobData['experience'] ?? 'Senior');
    selectedWorkFit = _mapWorkFit(widget.jobData['work_fit'] ?? 'Remote');
    selectedPaymentType = _capitalizeFirst(widget.jobData['payment'] ?? 'Hourly');
    selectedPostingType = _capitalizeFirst(widget.jobData['industry'] ?? 'Personal');
    selectedLocation = widget.jobData['location'] ?? 'Ghana';
    selectedCategory = widget.jobData['category'] ?? 1;
    
    _locationController.text = selectedLocation;
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  String _mapWorkFit(String workFit) {
    switch (workFit.toLowerCase()) {
      case 'full-time':
      case 'on-site':
        return 'On-site';
      case 'remote':
        return 'Remote';
      case 'hybrid':
        return 'Hybrid';
      default:
        return 'Remote';
    }
  }

  Future<void> _loadCategories() async {
    try {
      final response = await ApiHelper.get('/user/interests');
      if (response.success) {
        setState(() {
          categories = List<Map<String, dynamic>>.from(response.data['interests'] ?? []);
        });
      }
    } catch (e) {}
  }

  Future<void> _updateJob() async {
    if (_jobTitleController.text.trim().isEmpty ||
        _companyController.text.trim().isEmpty ||
        _salaryController.text.trim().isEmpty ||
        _jobDescriptionController.text.trim().isEmpty ||
        _jobRequirementController.text.trim().isEmpty) {
      showCustomToast(context, "Error", "Please fill all required fields");
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final response = await ApiHelper.post('/user/edit-job', {
        'job_id': jobId,
        'title': _jobTitleController.text.trim(),
        'company': _companyController.text.trim(),
        'experience': selectedExperience.toLowerCase(),
        'work_fit': selectedWorkFit.toLowerCase().replaceAll('-', '_'),
        'payment': selectedPaymentType,
        'posting_type': selectedPostingType,
        'location': selectedLocation,
        'salary': _salaryController.text.trim(),
        'category': selectedCategory,
        'description': _jobDescriptionController.text.trim(),
        'requirement': _jobRequirementController.text.trim(),
      });

      if (response.success) {
        showCustomToast(context, "Success", "Job updated successfully!");
        Navigator.pop(context, true);
      } else {
        showCustomToast(context, "Error", response.message);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to update job. Please check your connection.");
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back, size: 24, color: Colors.black),
                  ),
                  Expanded(
                    child: Text(
                      'Edit Job',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                  ),
                  SizedBox(width: 24),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16),
                    
                    _buildLabel('Job Title *'),
                    _buildTextField(controller: _jobTitleController, hintText: 'e.g Senior UI Designer'),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Company *'),
                    _buildTextField(controller: _companyController, hintText: 'TechCorp Inc'),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Posting Type *'),
                    _buildDropdown(
                      value: selectedPostingType,
                      items: ['Personal', 'Company'],
                      onChanged: (value) => setState(() => selectedPostingType = value!),
                    ),
                    
                    SizedBox(height: 24),
                    
                    if (categories.isNotEmpty) ...[
                      _buildLabel('Category *'),
                      _buildCategoryDropdown(),
                      SizedBox(height: 24),
                    ],
                    
                    _buildLabel('Experience Level *'),
                    _buildDropdown(
                      value: selectedExperience,
                      items: ['Senior', 'Mid-level', 'Junior', 'Entry-level'],
                      onChanged: (value) => setState(() => selectedExperience = value!),
                    ),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Work Fit *'),
                    _buildDropdown(
                      value: selectedWorkFit,
                      items: ['Remote', 'On-site', 'Hybrid'],
                      onChanged: (value) => setState(() => selectedWorkFit = value!),
                    ),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Payment Type *'),
                    _buildDropdown(
                      value: selectedPaymentType,
                      items: ['Hourly', 'Daily','Weekly','Monthly'],
                      onChanged: (value) => setState(() => selectedPaymentType = value!),
                    ),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Location *'),
                    _buildLocationField(),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Salary *'),
                    _buildTextField(controller: _salaryController, hintText: '5000', keyboardType: TextInputType.number),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Job Description *'),
                    _buildTextField(controller: _jobDescriptionController, hintText: 'Describe the role and responsibilities', maxLines: 4),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Job Requirement *'),
                    _buildTextField(controller: _jobRequirementController, hintText: 'Describe the job requirements', maxLines: 4),
                    
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            Padding(
              padding: EdgeInsets.all(20),
              child: GestureDetector(
                onTap: isSubmitting ? null : _updateJob,
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isSubmitting ? Colors.grey[300] : Color(0xFFFF6B35),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: isSubmitting
                        ? CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                        : Text(
                            'Update Job',
                            style: TextStyle(
                              color: isSubmitting ? Colors.grey[600] : Colors.white,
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
      ),
    );
  }

  Widget _buildLocationField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: _locationController,
        googleAPIKey: googleApiKey,
        inputDecoration: InputDecoration(
          hintText: 'Search for a location',
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
          prefixIcon: Icon(Icons.location_on, color: Colors.grey[600]),
        ),
        textStyle: TextStyle(fontSize: 16, color: Colors.black),
        debounceTime: 600,
        countries: ["gh", "ng", "ke", "za", "us", "gb", "ca"],
        isLatLngRequired: false,
        getPlaceDetailWithLatLng: (Prediction prediction) {
          setState(() => selectedLocation = prediction.description ?? '');
        },
        itemClick: (Prediction prediction) {
          _locationController.text = prediction.description ?? '';
          setState(() => selectedLocation = prediction.description ?? '');
        },
        seperatedBuilder: Divider(height: 1, color: Colors.grey[200]),
        containerHorizontalPadding: 10,
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.grey[600], size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    prediction.description ?? '',
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black)),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
        style: TextStyle(fontSize: 16, color: Colors.black),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items.map((String item) {
          return DropdownMenuItem<String>(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
        style: TextStyle(fontSize: 16, color: Colors.black),
        dropdownColor: Colors.white,
        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButtonFormField<int>(
        value: selectedCategory,
        items: categories.map((category) {
          return DropdownMenuItem<int>(
            value: category['id'],
            child: Text(category['title']),
          );
        }).toList(),
        onChanged: (value) => setState(() => selectedCategory = value!),
        decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
        style: TextStyle(fontSize: 16, color: Colors.black),
        dropdownColor: Colors.white,
        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
      ),
    );
  }

  @override
  void dispose() {
    _jobTitleController.dispose();
    _companyController.dispose();
    _salaryController.dispose();
    _jobDescriptionController.dispose();
    _jobRequirementController.dispose();
    _locationController.dispose();
    super.dispose();
  }
}