import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../viewmodels/auth_viewmodel.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final ApiService apiService = ApiService();

  late String phone;
  late bool exists;

  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  bool loading = false;
  int timer = 30;
  bool isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!isInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments;

      if (args is Map<String, dynamic>) {
        phone = args['phone'] ?? '';
        exists = args['exists'] ?? false;
      } else {
        phone = '';
        exists = false;
      }

      startTimer();
      isInitialized = true;
    }
  }

  void startTimer() {
    timer = 30;

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted || timer == 0) return false;

      setState(() {
        timer--;
      });

      return true;
    });
  }

  String getOtp() {
    return otpController.text;
  }

  final authVM = AuthViewModel();

  void verifyOtp() async {
    setState(() => loading = true);

    final result = await authVM.verifyOtp(phone, getOtp());

    if (!mounted) return;

    setState(() => loading = false);

    if (result['success']) {
      if (exists) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(
          context,
          '/register',
          arguments: {'phone': phone},
        );
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result['message'])));
    }
  }

  void resendOtp() async {
    try {
      await apiService.sendOtp(phone);
      startTimer();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("OTP resent")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to resend OTP")));
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }

  Widget otpBox(int index) {
    final otp = otpController.text;
    final char = index < otp.length ? otp[index] : '';
    final isActive = otp.length == index || (otp.length == 6 && index == 5);

    return SizedBox(
      width: 45,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: isActive ? Colors.black : Colors.grey.shade400,
            width: isActive ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            char,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            const Text(
              "Enter 6-digit code",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              "Code sent to +91 $phone",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 10),

            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Text(
                "Change number",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 30),

            GestureDetector(
              onTap: () => otpFocusNode.requestFocus(),
              child: Column(
                children: [
                  SizedBox(
                    height: 0,
                    width: 0,
                    child: TextField(
                      controller: otpController,
                      focusNode: otpFocusNode,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                        isCollapsed: true,
                      ),
                      style: const TextStyle(
                        color: Colors.transparent,
                        fontSize: 1,
                      ),
                      cursorColor: Colors.transparent,
                      showCursor: false,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, otpBox),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: timer > 0
                  ? Text("Resend OTP in 00:${timer.toString().padLeft(2, '0')}")
                  : TextButton(
                      onPressed: resendOtp,
                      child: const Text("Resend OTP"),
                    ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : verifyOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Verify", style: TextStyle(fontSize: 16)),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
