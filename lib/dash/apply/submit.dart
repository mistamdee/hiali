import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ApplicationSuccessScreen extends StatelessWidget {
  final String jobTitle;
  
  const ApplicationSuccessScreen({
    Key? key,
    required this.jobTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success SVG Icon
              SvgPicture.asset(
                'assets/icons/success.svg',
                width: 100,
                height: 100,
              ),
              
              SizedBox(height: 48),
              
              // Success Title
              Text(
                'Application Sent',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              
              SizedBox(height: 16),
              
              // Success Message
              Text(
                'Your application for $jobTitle has been submitted successfully.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 48),
              
              // Done Button
              GestureDetector(
                onTap: () {
 Navigator.pushNamedAndRemoveUntil(
  context,
  '/dash',
  (route) => false,
  arguments: {'tab': 1},
);                },
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Center(
                    child: Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}