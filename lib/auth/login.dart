import 'package:flutter/material.dart';
import 'package:hiali/auth/interests.dart';
import 'package:hiali/dash/index.dart';
import 'package:hiali/auth/confirm_email.dart';
import 'package:hiali/helpers/helpers.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:linkedin_login/linkedin_login.dart';

class Login extends StatefulWidget {
  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  // Google Sign In
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
      forceCodeForRefreshToken: true, // Forces fresh login

  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiHelper.postNoAuth('/auth/login', {
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
            'fcm_token': await CacheHelper.getFCMToken(),
      });

      setState(() => _isLoading = false);

      if (response.success) {
         // Save login data
      await CacheHelper.saveToken(response.data['access_token']);
      await CacheHelper.setLoggedIn(true);
      await CacheHelper.saveUser({
        'user': response.data['user'],
        'email_verified_at': response.data['user']['email_verified_at'],
      });

      showCustomToast(context, "Welcome Back!", "Login successful", isSuccess: true,);

      // Check if profile is complete
      final hasInterests = response.data['has_interests'] ?? false;
      
      if (!hasInterests) {
        // Redirect to interests setup
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Interests()),
        );
      } else {
        // Navigate to dashboard
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/dash',
          (route) => false,
        );
      }
      } else {
        // Check if it's an email verification error
        if (response.statusCode == 403) {
          // User needs to verify email
          showCustomToast(
            context,
            "Email Not Verified",
            response.message,
             isSuccess: false,
          );

          // Navigate to email confirmation screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ConfirmEmail(email: _emailController.text.trim()),
            ),
          );
        } else {
          // Other login errors
          showCustomToast(
            context,
            "Login Failed",
            response.message,
             isSuccess: false,
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      showCustomToast(
        context,
        "Error",
        "Something went wrong. Please try again.",
         isSuccess: false,
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
          await _googleSignIn.signOut();

      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        
        // Send to your backend
        final response = await ApiHelper.postNoAuth('/auth/google', {
          'access_token': googleAuth.accessToken,
          'email': googleUser.email,
          'name': googleUser.displayName,
          'google_id': googleUser.id,
          'fcm_token': await CacheHelper.getFCMToken(),
        });

        setState(() => _isLoading = false);

        if (response.success) {
          // Save login data
          await CacheHelper.saveToken(response.data['access_token']);
          await CacheHelper.setLoggedIn(true);
          await CacheHelper.saveUser({
            'user': response.data['user'],
            'email_verified_at': response.data['user']['email_verified_at'],
          });

          showCustomToast(context, "Welcome!", "Google login successful", isSuccess: true,);

          // Check if profile is complete
          final hasInterests = response.data['has_interests'] ?? false;
          
          if (!hasInterests) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Interests()),
            );
          } else {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/dash',
              (route) => false,
            );
          }
        } else {
          showCustomToast(context, "Login Failed", response.message, isSuccess: false,);
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      showCustomToast(context, "Error", "Google sign in failed. Please try again.", isSuccess: false,);
    }
  }

  Future<void> _handleLinkedInSignIn() async {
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
              showCustomToast(context, "Error", "LinkedIn sign in failed", isSuccess: false,);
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
          await CacheHelper.saveToken(response.data['access_token']);
          await CacheHelper.saveUser(response.data);
          await CacheHelper.setLoggedIn(true);

          showCustomToast(context, "Welcome!", "LinkedIn login successful", isSuccess: true,);

          if (response.data['profile_complete'] == true) {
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
        } else {
          showCustomToast(context, "Login Failed", response.message, isSuccess: false,);
        }
      }
    } catch (e) {
      showCustomToast(context, "Error", "LinkedIn sign in failed. Please try again.", isSuccess: false,);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 24),
                
                // Back button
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
                
                // Title with waving hand emoji
                Text(
                  'Welcome Back 👋',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D1D1D),
                    letterSpacing: -0.64,
                  ),
                ),
                
                SizedBox(height: 8),
                
                // Subtitle
                Text(
                  'Login to continue swiping through jobs\nmade for you.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF737373),
                    height: 1.5,
                  ),
                ),
                
                SizedBox(height: 40),
                
                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Email field
                      Text(
                        'Email address',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1D1D1D),
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          hintText: 'hello@gmail.com',
                          hintStyle: TextStyle(
                            color: Color(0xFFCCCCCC),
                            fontSize: 16,
                          ),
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
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 20),
                      
                      // Password field with forgot password
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1D1D1D),
                            ),
                          ),
                          GestureDetector(
                            onTap: _isLoading ? null : () {
                              // Navigate to forgot password
                              print('Forgot password tapped');
                            },
                            child: Text(
                              'I forgot my password',
                              style: TextStyle(
                                fontSize: 14,
                                color: _isLoading ? Color(0xFFCCCCCC) : Color(0xFF737373),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          hintText: '•••••••',
                          hintStyle: TextStyle(
                            color: Color(0xFFCCCCCC),
                            fontSize: 16,
                          ),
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
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          suffixIcon: GestureDetector(
                            onTap: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                            child: Icon(
                              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                              color: Color(0xFF737373),
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 40),
                      
                      // Login button
                      Container(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFFF7242),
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
                                  'Login',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      
                      SizedBox(height: 24),
                      
                      // Continue with Google
                      Container(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _handleGoogleSignIn,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Color(0xFFE0E0E0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(78),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                               Image.asset(
                                'assets/icons/google.png', // Add Google icon
                                width: 24,
                                height: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Continue with Google',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF393939),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 16),
                      
                      // Continue with LinkedIn
                      Container(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _handleLinkedInSignIn,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Color(0xFFE0E0E0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(78),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                               Image.asset(
                                'assets/icons/linkedin.png', // Add LinkedIn icon
                                width: 24,
                                height: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Continue with Linkedin',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF393939),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 40),
                      
                      // Create account link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Don\'t have an account? ',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF737373),
                            ),
                          ),
                          GestureDetector(
                            onTap: _isLoading ? null : () {
                              Navigator.pop(context); // Go back to startup/register flow
                            },
                            child: Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _isLoading ? Color(0xFF737373) : Color(0xFF1D1D1D),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}