import 'package:flutter/material.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PostNewJobScreen extends StatefulWidget {
  @override
  _PostNewJobScreenState createState() => _PostNewJobScreenState();
}

class _PostNewJobScreenState extends State<PostNewJobScreen> {
  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _jobDescriptionController = TextEditingController();
  final TextEditingController _jobRequirementController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  
  String selectedExperience = 'Senior';
  String selectedWorkFit = 'Remote';
  String selectedPaymentType = 'Hourly';
  String selectedPostingType = 'Personal';
  String selectedLocation = 'Accra, Ghana';
  int selectedCategory = 1;
  bool isSubmitting = false;

  List<Map<String, dynamic>> categories = [];
  final String googleApiKey = "AIzaSyDTqJJp1AdzBGOWXb3-lhUYRlg9QIO8kDw";

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _jobRequirementController.text = 'SHS, Diploma, BSC';
    _locationController.text = selectedLocation;
  }

  Future<void> _loadCategories() async {
    try {
      final response = await ApiHelper.get('/user/interests');
      if (response.success) {
        setState(() {
          categories = List<Map<String, dynamic>>.from(response.data['interests'] ?? []);
          if (categories.isNotEmpty) {
            selectedCategory = categories.first['id'];
          }
        });
      }
    } catch (e) {}
  }

  Future<void> _initiatePayment() async {
    if (_jobTitleController.text.trim().isEmpty ||
        _companyController.text.trim().isEmpty ||
        _salaryController.text.trim().isEmpty ||
        _jobDescriptionController.text.trim().isEmpty ||
        _jobRequirementController.text.trim().isEmpty) {
      showCustomToast(context, "Error", "Please fill all required fields", isSuccess: false);
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final response = await ApiHelper.post('/user/initialize-job-payment', {
        'amount': 5000,
      });

      setState(() => isSubmitting = false);

      if (response.success) {
        final paymentUrl = response.data['authorization_url'];
        final reference = response.data['reference'];
        
        final paymentSuccess = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentWebView(url: paymentUrl, reference: reference),
          ),
        );

        if (paymentSuccess == true) {
          await _verifyAndPostJob(reference);
        }
      } else {
        showCustomToast(context, "Error", response.message, isSuccess: false);
      }
    } catch (e) {
      setState(() => isSubmitting = false);
      showCustomToast(context, "Error", "Failed to initialize payment", isSuccess: false);
    }
  }

  Future<void> _verifyAndPostJob(String reference) async {
    setState(() => isSubmitting = true);
    
    try {
      final verifyResponse = await ApiHelper.get('/user/verify-payment/$reference');
      
      if (!verifyResponse.success) {
        showCustomToast(context, "Error", "Payment verification failed", isSuccess: false);
        setState(() => isSubmitting = false);
        return;
      }

      await _postJob(reference);
    } catch (e) {
      setState(() => isSubmitting = false);
      showCustomToast(context, "Error", "Failed to verify payment", isSuccess: false);
    }
  }

  Future<void> _postJob(String paymentReference) async {
    setState(() => isSubmitting = true);
    
    try {
      final response = await ApiHelper.post('/user/store-work', {
        'title': _jobTitleController.text.trim(),
        'company': _companyController.text.trim(),
        'experience': selectedExperience,
        'work_fit': selectedWorkFit,
        'payment': selectedPaymentType,
        'posting_type': selectedPostingType,
        'location': selectedLocation,
        'salary': _salaryController.text.trim(),
        'category': selectedCategory,
        'description': _jobDescriptionController.text.trim(),
        'requirement': _jobRequirementController.text.trim(),
        'ref': paymentReference,
      });

      if (response.success) {
        showCustomToast(context, "Job Posted", "Job posted successfully!", isSuccess: true);
        Navigator.pop(context, true);
      } else {
        showCustomToast(context, "Error", response.message, isSuccess: false);
      }
    } catch (e) {
      showCustomToast(context, "Error", "Failed to post job", isSuccess: false);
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
                      'Post New Job',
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
                    _buildTextField(controller: _jobDescriptionController, hintText: 'Describe the role', maxLines: 4),
                    
                    SizedBox(height: 24),
                    
                    _buildLabel('Job Requirement *'),
                    _buildTextField(controller: _jobRequirementController, hintText: 'SHS, Diploma, BSC', maxLines: 4),
                    
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            _buildPaymentButton(),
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

  Widget _buildPaymentButton() {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0xFFFFF4E6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFFFF6B35).withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFFFF6B35), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Posting fee: GHS 50.00',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'We accept Card, MTN MoMo, Vodafone Cash & AirtelTigo Money',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          GestureDetector(
            onTap: isSubmitting ? null : _initiatePayment,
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
                        'Pay & Post Job',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
        items: items.map((item) => DropdownMenuItem<String>(value: item, child: Text(item))).toList(),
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
            value: category['id'] as int,
            child: Text(category['title'] as String),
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

class PaymentWebView extends StatefulWidget {
  final String url;
  final String reference;

  PaymentWebView({required this.url, required this.reference});

  @override
  _PaymentWebViewState createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          if (request.url.startsWith('hiali://payment')) {
            final uri = Uri.parse(request.url);
            final status = uri.queryParameters['status'];
            
            if (status == 'success') {
              Navigator.pop(context, true);
            } else {
              Navigator.pop(context, false);
            }
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Complete Payment', style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}