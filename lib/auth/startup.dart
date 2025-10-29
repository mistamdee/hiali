import 'package:flutter/material.dart';
import 'package:hiali/auth/interests.dart';
import 'package:hiali/auth/login.dart';
import 'package:hiali/auth/privacy_policy_widget.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:linkedin_login/linkedin_login.dart';

class Startup extends StatefulWidget {
  @override
  _StartupState createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _signInWithGoogle() async {
    print('GOOGLE BUTTON CLICKED');
    setState(() => _isLoading = true);
    
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      final response = await ApiHelper.postNoAuth('/auth/google', {
        'access_token': googleAuth.accessToken,
        'fcm_token': await CacheHelper.getFCMToken(),
      });
      
      if (response.success) {
        await _saveUserData(response.data);
        _navigateBasedOnProfile(response.data);
      } else {
        _showError(response.message);
      }
    } catch (e) {
      _showError('Google sign in failed: ${e.toString()}');
      print("Google sign in error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithLinkedIn() async {
    print('LINKEDIN BUTTON CLICKED');
    setState(() => _isLoading = true);
    
    try {
      final result = await Navigator.push<UserSucceededAction>(
        context,
        MaterialPageRoute(
          builder: (context) => LinkedInUserWidget(
            clientId: '77nuh3mxxh4wfu',
            clientSecret: 'H6w9wyGr7Jop3Fb8',
            redirectUrl: 'https://hiali.getseesail.com/auth/linkedin/callback',
            onGetUserProfile: (UserSucceededAction linkedInUser) {
              Navigator.pop(context, linkedInUser);
            },
            onError: (UserFailedAction error) {
              Navigator.pop(context);
              _showError('LinkedIn sign in failed');
            },
          ),
        ),
      );

      if (result != null) {
        final response = await ApiHelper.postNoAuth('/auth/linkedin', {
          'access_token': result.user.token?.accessToken,
          'fcm_token': await CacheHelper.getFCMToken(),
        });
        
        if (response.success) {
          await _saveUserData(response.data);
          _navigateBasedOnProfile(response.data);
        } else {
          _showError(response.message);
        }
      }
    } catch (e) {
      _showError('LinkedIn sign in failed: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveUserData(Map<String, dynamic> data) async {
    await CacheHelper.saveToken(data['access_token']);
    await CacheHelper.saveUser(data);
    await CacheHelper.setLoggedIn(true);
  }

  void _navigateBasedOnProfile(Map<String, dynamic> data) {
    if (data['profile_complete'] == true) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dash',
        (route) => false,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Interests()),
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('===== STARTUP WIDGET BUILD CALLED =====');
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: EdgeInsets.only(top: 38, bottom: 20),
                        child: Row(
                          children: [
                            Image.asset('assets/logo.png', height: 34),
                          ],
                        ),
                      ),

                      Spacer(flex: 2),

                      // Main content
                      Column(
                        children: [
                          Text(
                            'Start your journey',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1D1D1D),
                              letterSpacing: -0.64,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Skip the hassle. Find the right job in seconds.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF737373),
                              letterSpacing: -0.32,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 36),

                          // Google Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _isLoading ? null : _signInWithGoogle,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Color(0xFFD0D5DD)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(78),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset('assets/icons/google.png', width: 24, height: 24),
                                  SizedBox(width: 8),
                                  Text('Continue with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF393939))),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 12),

                          // LinkedIn Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _isLoading ? null : _signInWithLinkedIn,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Color(0xFFD0D5DD)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(58),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset('assets/icons/linkedin.png', width: 24, height: 24),
                                  SizedBox(width: 8),
                                  Text('Continue with Linkedin', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF393939))),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 12),

                          // Email Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _isLoading ? null : () {
                                print('EMAIL BUTTON CLICKED');
                                Navigator.pushNamed(context, '/register');
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Color(0xFFD0D5DD)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(78),
                                ),
                              ),
                              child: Text('Continue with Email', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF393939))),
                            ),
                          ),

                          SizedBox(height: 24),

                          // Sign in link
                          GestureDetector(
                            onTap: _isLoading ? null : () {
                              print('SIGN IN LINK CLICKED');
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
                            },
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(fontSize: 16, color: Color(0xFF737373)),
                                children: [
                                  TextSpan(text: 'Already have an account? '),
                                  TextSpan(
                                    text: 'Sign in',
                                    style: TextStyle(color: Color(0xFFFF7242), fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      Spacer(flex: 3),

                      // Terms
                      Padding(
                        padding: EdgeInsets.only(bottom: 34),
                        child: TermsPrivacyText(privacyUrl: "https://gethiali.com/privacy",termsUrl: "https://gethiali.com/terms",)
                        // Text(
                        //   'By continuing, you automatically accept our Terms & Conditions. Privacy Policy',
                        //   textAlign: TextAlign.center,
                        //   style: TextStyle(fontSize: 16, color: Color(0xFF737373)),
                        // ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF7242)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}