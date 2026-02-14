import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skill_swap/desktop/presentation/select_skills/select_track.dart';
import '../widgets/custom_auth.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool isResend = false;
  int secondsRemaining = 40;
  Timer? timer;

  List<String> codeDigits = List.filled(4, "");
  List<FocusNode> focusNodes = List.generate(4, (_) => FocusNode());

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        if (secondsRemaining > 0) {
          secondsRemaining--;
        } else {
          isResend = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    for (var node in focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void goNextPage() {
    Get.to(SelectTrackScreen());
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    final fieldWidth = screenWidth * 0.12;
    final fieldHeight = screenHeight * 0.07;
    final horizontalPadding = screenWidth * 0.05;
    final verticalPadding = screenHeight * 0.05;
    final fontSize = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: CustomAuth(
                    title: 'Verify Your Email',
                    subTitle: 'Enter the 4-digit code sent to ${widget.email}.',
                    childWidget: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        6,
                        (index) => Container(
                          width: fieldWidth,
                          height: fieldHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE6E7FF)),
                          ),
                          child: TextField(
                            focusNode: focusNodes[index],
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            keyboardType: TextInputType.number,
                            style: TextStyle(
                              fontSize: fontSize,
                              color: Colors.black,
                            ),
                            decoration: const InputDecoration(
                              counterText: "",
                              border: InputBorder.none,
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                codeDigits[index] = value;
                                if (index < 5) {
                                  FocusScope.of(context)
                                      .requestFocus(focusNodes[index + 1]);
                                } else {
                                  FocusScope.of(context).unfocus();
                                }
                              } else {
                                codeDigits[index] = "";
                                if (index > 0) {
                                  FocusScope.of(context)
                                      .requestFocus(focusNodes[index - 1]);
                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    buttonText: 'Verify',
                    onPressed: () {
                      final code = codeDigits.join();
                      if (code.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please enter all 6 digits"),
                          ),
                        );
                        return;
                      }
                      // UI فقط حاليا
                      goNextPage();
                    },
                    bottomText: isResend
                        ? "Didn't receive the code? "
                        : "Resend code in 00:${secondsRemaining.toString().padLeft(2, '0')}",
                    bottomActionText: isResend ? 'Resend' : '',
                    onBottomTap: isResend
                        ? () {
                            setState(() {
                              isResend = false;
                              secondsRemaining = 40;
                            });
                            startTimer();
                          }
                        : () {},
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
