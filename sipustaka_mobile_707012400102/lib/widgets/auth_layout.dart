import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(8, 8, 24, 32),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    icon: Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 24),
                        Text(
                          'SiPustaka',
                          style: TextStyle(
                            fontFamily: AppFonts.serif,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.primary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          height: 2,
                          width: 40,
                          color: context.textDark,
                        ),
                        SizedBox(height: 24),
                        Text(
                          title,
                          style: TextStyle(
                            fontFamily: AppFonts.serif,
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                            color: context.textDark,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            color: context.textGrey,
                          ),
                        ),
                        SizedBox(height: 32),
                        child,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
