import 'package:oncash_customer/utils/common_import.dart';
import 'package:otp_autofill/otp_autofill.dart';

class LoginOtpBottomSheet extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final bool isDismissible;

  const LoginOtpBottomSheet({
    required this.onLoginSuccess,
    this.isDismissible = true,
    super.key,
  });

  @override
  State<LoginOtpBottomSheet> createState() => _LoginOtpBottomSheetState();
}

class _LoginOtpBottomSheetState extends State<LoginOtpBottomSheet> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _otpFocusNode = FocusNode();

  bool _isOtpSent = false;
  bool _isLoading = false;
  String _phoneNumber = '';

  Timer? _resendTimer;
  int _resendCountdown = 0;

  // OTP AutoFill
  late OTPInteractor _otpInteractor;
  OTPTextEditController? _otpTextController;

  @override
  void initState() {
    super.initState();
    _initOtpAutoFill();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _phoneFocusNode.requestFocus();
    });
  }

  //────────────────────────────────────────────
  // OTP AUTO FILL SETUP
  //────────────────────────────────────────────
  Future<void> _initOtpAutoFill() async {
    if (!Platform.isAndroid) return;

    try {
      _otpInteractor = OTPInteractor();

      final signature = await _otpInteractor.getAppSignature();
      appLog("🔑 App Signature: $signature");

      _otpTextController =
          OTPTextEditController(
            codeLength: 4,
            otpInteractor: _otpInteractor,
            onCodeReceive: (code) {
              if (_isOtpSent && code.isNotEmpty && mounted) {
                setState(() {
                  _otpController.text = code;
                });

                // Auto verify after OTP is received
                if (code.length == 4) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted) _verifyOtp();
                  });
                }
              }
            },
          )..startListenUserConsent((message) {
            // Extract 4 digit OTP from SMS
            return RegExp(r'(\d{4})').stringMatch(message ?? '') ?? '';
          });
    } catch (e) {
      appLog("❌ OTP Autofill Init Error: $e");
    }
  }

  void _startResendCountdown() {
    _resendCountdown = 30;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendCountdown = 0);
      } else {
        if (mounted) setState(() => _resendCountdown--);
      }
    });
  }

  void _sendOtp() async {
    if (_isLoading || _resendCountdown > 0) return;

    String phone = _phoneController.text.trim();
    if (phone.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
      Get.snackbar("Error", "Please enter a valid 10-digit phone number");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final sent = await HomeController.to.handleLogin(phone);
      if (!mounted) return;
      if (!sent) {
        setState(() => _isLoading = false);
        return;
      }

      setState(() {
        _isLoading = false;
        _isOtpSent = true;
        _phoneNumber = phone;
      });

      _startResendCountdown();

      _phoneFocusNode.unfocus();
      _otpFocusNode.requestFocus();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _verifyOtp() async {
    String otp = _otpController.text.trim();
    if (otp.length != 4) {
      Get.snackbar("Error", "Please enter the 4-digit OTP");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final verified = await HomeController.to.verifyOtp(_phoneNumber, otp);
      if (!mounted) return;
      setState(() => _isLoading = false);
      // Stay on the OTP step when the code is wrong.
      if (!verified) return;

      FocusScope.of(context).unfocus();
      Navigator.pop(context);
      widget.onLoginSuccess();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpTextController?.stopListen();
    _phoneController.dispose();
    _otpController.dispose();
    _phoneFocusNode.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.isDismissible)
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

            const SizedBox(height: 20),

            CommonText(
              _isOtpSent ? 'Enter OTP' : 'Log In with Your Phone Number',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.blackColor,
            ),

            const SizedBox(height: 8),

            CommonText(
              _isOtpSent
                  ? 'We have sent a 4-digit OTP to +91 $_phoneNumber'
                  : 'Enter your phone number to receive an OTP',
              fontSize: 14,
              color: Colors.grey[600],
            ),

            const SizedBox(height: 30),

            if (!_isOtpSent) ...[
              // Phone Input
              TextField(
                controller: _phoneController,
                focusNode: _phoneFocusNode,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  prefixText: '+91 ',
                  hintText: 'Mobile number',
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.whiteColor,
                ),
              ),
              const SizedBox(height: 20),
              CommonButton(
                onPressed: _isLoading ? null : _sendOtp,
                color: AppColors.primaryColor,
                foregroundColor: AppColors.whiteColor,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.whiteColor,
                          strokeWidth: 2,
                        ),
                      )
                    : const CommonText('Send OTP'),
              ),
            ] else ...[
              // OTP Input with AutoFill
              TextField(
                controller: _otpTextController ?? _otpController,
                focusNode: _otpFocusNode,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  hintText: 'Enter 4-digit OTP',
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.whiteColor,
                ),
              ),
              const SizedBox(height: 20),
              CommonButton(
                onPressed: _isLoading ? null : _verifyOtp,
                color: AppColors.primaryColor,
                foregroundColor: AppColors.whiteColor,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.whiteColor,
                          strokeWidth: 2,
                        ),
                      )
                    : const CommonText('Verify & Continue'),
              ),
              const SizedBox(height: 15),
              GestureDetector(
                onTap: (_isLoading || _resendCountdown > 0) ? null : _sendOtp,
                child: CommonText(
                  _resendCountdown > 0
                      ? "Resend OTP in ${_resendCountdown}s"
                      : "Resend OTP",
                  color: _resendCountdown > 0
                      ? Colors.grey[600]
                      : AppColors.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
