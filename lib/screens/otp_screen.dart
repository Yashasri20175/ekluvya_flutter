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

  late final List<TextEditingController> otpControllers;
  late final List<FocusNode> otpFocusNodes;

  bool loading = false;
  int timer = 30;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    otpControllers = List.generate(6, (_) => TextEditingController());
    otpFocusNodes = List.generate(6, (_) => FocusNode());
  }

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
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          otpFocusNodes.first.requestFocus();
        }
      });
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
    return otpControllers.map((controller) => controller.text).join();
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
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final focusNode in otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _focusOtpField(int index, {bool selectAll = false}) {
    if (index < 0 || index >= otpFocusNodes.length) {
      return;
    }

    otpFocusNodes[index].requestFocus();
    final text = otpControllers[index].text;
    otpControllers[index].selection = selectAll
        ? TextSelection(baseOffset: 0, extentOffset: text.length)
        : TextSelection.collapsed(offset: text.length);
  }

  void _setOtpValue(String value, {int startIndex = 0}) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return;
    }

    for (var i = startIndex; i < otpControllers.length; i++) {
      final digitIndex = i - startIndex;
      otpControllers[i].text = digitIndex < digits.length ? digits[digitIndex] : '';
    }

    final nextIndex = (startIndex + digits.length).clamp(0, otpFocusNodes.length - 1);
    _focusOtpField(nextIndex);

    setState(() {});
  }

  void _handleOtpChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length > 1) {
      _setOtpValue(digits, startIndex: index);
      return;
    }

    otpControllers[index].value = TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );

    if (digits.isNotEmpty && index < otpFocusNodes.length - 1) {
      _focusOtpField(index + 1);
    } else if (digits.isEmpty && index > 0) {
      _focusOtpField(index - 1);
    }

    setState(() {});
  }

  Widget otpBox(int index) {
    return SizedBox(
      width: 45,
      height: 56,
      child: TextField(
        controller: otpControllers[index],
        focusNode: otpFocusNodes[index],
        autofocus: index == 0,
        keyboardType: TextInputType.number,
        textInputAction: index == 5
            ? TextInputAction.done
            : TextInputAction.next,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20),
        cursorColor: Colors.black,
        showCursor: true,
        maxLength: 1,
        autofillHints: index == 0 ? const [AutofillHints.oneTimeCode] : null,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        onTap: () {
          _focusOtpField(index, selectAll: otpControllers[index].text.isNotEmpty);
          setState(() {});
        },
        onChanged: (value) => _handleOtpChanged(index, value),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black, width: 1.5),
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

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, otpBox),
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
                onPressed: loading || getOtp().length != 6 ? null : verifyOtp,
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
