import 'package:flutter/material.dart';
import 'package:hiali/auth/interests.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:url_launcher/url_launcher.dart';

class ConfirmEmail extends StatefulWidget {
  final String email;

  const ConfirmEmail({Key? key, required this.email}) : super(key: key);

  @override
  _ConfirmEmailState createState() => _ConfirmEmailState();
}

class _ConfirmEmailState extends State<ConfirmEmail> {
  bool _isResending = false;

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
                  width: MediaQuery.of(context).size.width * 0.10, // 2/3 progress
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
                      onTap: () => Navigator.pop(context),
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
                    
                    SizedBox(height: 60),
                    
                    // Title
                    Text(
                      'Check your inbox',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D1D1D),
                        letterSpacing: -0.64,
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Description with email
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF737373),
                          height: 1.5,
                        ),
                        children: [
                          TextSpan(text: 'We\'ve sent a confirmation link to '),
                          TextSpan(
                            text: widget.email,
                            style: TextStyle(
                              color: Color(0xFF1D1D1D),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(text: '. Follow the instructions to confirm your account.'),
                        ],
                      ),
                    ),
                    
                    Spacer(),
                    
                    // Open Email App button
                    Container(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () => _openEmailApp(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFFF7242),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(78),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Open Email App',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Skip button (navigate to Interests)
                
                    SizedBox(height: 12),
                    
                    // Resend link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Didn\'t get the email? ',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF737373),
                          ),
                        ),
                        GestureDetector(
                          onTap: _isResending ? null : () => _resendEmail(context),
                          child: _isResending 
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF1D1D1D),
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Resend',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1D1D1D),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEmailApp(BuildContext context) async {
    try {
      // Try to open default email app with mailto
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: '', // Leave empty to just open the email app
      );
      
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        return;
      }

      // Fallback options for different email apps
      final List<Map<String, String>> emailApps = [
        {'name': 'Gmail', 'scheme': 'googlegmail://'},
        {'name': 'Outlook', 'scheme': 'ms-outlook://'},
        {'name': 'Yahoo Mail', 'scheme': 'ymail://'},
        {'name': 'Apple Mail', 'scheme': 'message://'},
      ];

      bool appOpened = false;
      for (final app in emailApps) {
        final Uri appUri = Uri.parse(app['scheme']!);
        if (await canLaunchUrl(appUri)) {
          await launchUrl(appUri);
          appOpened = true;
          break;
        }
      }

      if (!appOpened) {
        // Show message if no email app is available
        _showEmailAppNotFoundDialog(context);
      }
    } catch (e) {
      print('Error opening email app: $e');
      _showEmailAppNotFoundDialog(context);
    }
  }

  void _showEmailAppNotFoundDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('No Email App Found'),
          content: Text(
            'Please install an email app or check your email manually at ${widget.email}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: TextStyle(color: Color(0xFFFF7242)),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _resendEmail(BuildContext context) async {
    setState(() => _isResending = true);
    
    try {
      final response = await ApiHelper.postNoAuth('/auth/resend-verification', {
        'email': widget.email,
      });

      setState(() => _isResending = false);

   if (response.success) {
  // Success - show success message
  showCustomToast(
    context,
    "Email Sent!",
    response.message ?? "Verification email sent successfully",
    isSuccess: true,
  );
} else {
  // Error - show error message from server
  showCustomToast(
    context,
    "Failed to Send",
    response.message ?? "Could not send verification email",
    isSuccess: false,
  );
}
    } catch (e) {
      setState(() => _isResending = false);
      showCustomToast(
        context,
        "Error",
        "Something went wrong. Please try again.",
         isSuccess: false,
      );
    }
  }
}