import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            const Text(
              'Last updated: December 04, 2025\n\n'
              'This Privacy Policy describes Our policies and procedures on the collection, use and disclosure of Your information when You use the Service and tells You about Your privacy rights and how the law protects You.\n\n'
              'We use Your Personal data to provide and improve the Service. By using the Service, You agree to the collection and use of information in accordance with this Privacy Policy.\n\n'
              '1. Information Collection\n'
              'We collect information that you provide directly to us, such as mobile numbers and recharge details. This data is stored locally on your device.\n\n'
              '2. Use of Information\n'
              'We use the information to provide the recharge management features of the app.\n\n'
              '3. Data Security\n'
              'We take reasonable measures to help protect information about you from loss, theft, misuse and unauthorized access.\n\n'
              '4. Contact Us\n'
              'If you have any questions about this Privacy Policy, You can contact us.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
