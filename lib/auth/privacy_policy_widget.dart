import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TermsPrivacyText extends StatelessWidget {
  final String termsUrl;
  final String privacyUrl;

  const TermsPrivacyText({
    Key? key,
    required this.termsUrl,
    required this.privacyUrl,
  }) : super(key: key);

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 34),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF737373),
          ),
          children: [
            const TextSpan(
              text: 'By continuing, you automatically accept our ',
            ),
            TextSpan(
              text: 'Terms & Conditions',
              style: const TextStyle(
                color: Color(0xFF737373),
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w600,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => _launchURL(termsUrl),
            ),
            const TextSpan(
              text: '. ',
            ),
            TextSpan(
              text: 'Privacy Policy',
              style: const TextStyle(
                color: Color(0xFF737373),
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w600,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => _launchURL(privacyUrl),
            ),
          ],
        ),
      ),
    );
  }
}

// Usage Example:
// TermsPrivacyText(
//   termsUrl: 'https://yourwebsite.com/terms',
//   privacyUrl: 'https://yourwebsite.com/privacy',
// )