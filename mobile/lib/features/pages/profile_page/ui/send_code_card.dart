import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';

class SendCodeCard extends StatelessWidget {
  final String email;
  final bool isLoading;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  const SendCodeCard({
    super.key,
    required this.email,
    required this.isLoading,
    required this.onCancel,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: MyColors.color3,
              child: Icon(Icons.email_outlined, size: 40),
            ),
            SizedBox(height: 10),
            Text('Verify with your email', style: TextStyle(fontSize: 16)),
            SizedBox(height: 10),
            Text('We will send a verification code to '),
            Text(
              email,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 10),
            SizedBox(
              height: 50,
              width: 200,
              child: MaterialButton(
                onPressed: isLoading ? null : onSend,
                disabledColor: MyColors.basicColor,
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                color: MyColors.basicColor,
                child: isLoading
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MyColors.color3,
                        ),
                      )
                    : Text(
                        "Send Code To Email",
                        style: TextStyle(
                          color: MyColors.color3,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
              ),
            ),
            MaterialButton(
              onPressed: isLoading ? null : onCancel,
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              color: MyColors.color1,
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: MyColors.color3,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
