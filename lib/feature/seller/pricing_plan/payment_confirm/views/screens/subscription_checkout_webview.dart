import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_webview_app_bar.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/robust_webview_widget.dart';
import 'package:hamdann71/feature/seller/bottom_navbar/view/screen/seller_bottom_navbar.dart';

class SellerSubscriptionWebviewScreen extends StatefulWidget {
  const SellerSubscriptionWebviewScreen({
    super.key,
    required this.checkoutUrl,
    required this.planCode,
    required this.planName,
  });

  final String checkoutUrl;
  final String planCode;
  final String planName;

  @override
  State<SellerSubscriptionWebviewScreen> createState() =>
      _SellerSubscriptionWebviewScreenState();
}

class _SellerSubscriptionWebviewScreenState
    extends State<SellerSubscriptionWebviewScreen> {
  bool _hasCompletedFlow = false;

  @override
  void initState() {
    super.initState();
    AppLoggerHelper.info(
      'Opening seller subscription checkout for plan ${widget.planCode}',
    );
  }

  @override
  void dispose() {
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.checkoutUrl.isEmpty) {
      AppLoggerHelper.error('No checkout URL provided for subscription');
      return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Unable to start Stripe checkout',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const PaymentWebviewAppBar(),
            Expanded(
              child: RobustWebViewWidget(
                url: widget.checkoutUrl,
                onUrlChanged: _handleUrlChange,
                onLoadStart: () {
                  if (!EasyLoading.isShow) {
                    EasyLoading.show(status: 'Loading checkout...');
                  }
                },
                onLoadFinish: () {
                  if (EasyLoading.isShow) {
                    EasyLoading.dismiss();
                  }
                },
                onError: (error) {
                  AppLoggerHelper.error('Subscription WebView error: $error');
                  if (!_hasCompletedFlow) {
                    EasyLoading.showError('Failed to load Stripe checkout');
                    Get.back();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleUrlChange(String url) {
    if (_hasCompletedFlow) return;

    final normalized = url.toLowerCase();
    AppLoggerHelper.info('Subscription checkout URL changed: $url');

    if (_isSuccessUrl(normalized)) {
      _onPaymentSuccess();
    } else if (_isFailureUrl(normalized)) {
      _onPaymentFailure();
    }
  }

  bool _isSuccessUrl(String url) {
    return url.contains('success') ||
        url.contains('completed') ||
        (url.contains('payment_intent') && url.contains('succeeded'));
  }

  bool _isFailureUrl(String url) {
    return url.contains('cancel') ||
        url.contains('cancelled') ||
        url.contains('failed') ||
        url.contains('error');
  }

  Future<void> _onPaymentSuccess() async {
    if (_hasCompletedFlow) return;
    _hasCompletedFlow = true;

    EasyLoading.showSuccess('Subscription activated!');
    await StorageService.updatePlanStatus(
      isPaidPlan: true,
      subscriptionPlan: widget.planCode,
    );

    AppLoggerHelper.info(
      'Subscription successful for plan ${widget.planCode}. Redirecting to seller dashboard.',
    );

    Get.offAll(() => SellerBottomNavbar());
  }

  void _onPaymentFailure() {
    if (_hasCompletedFlow) return;
    _hasCompletedFlow = true;

    EasyLoading.showError('Payment was cancelled or failed');
    AppLoggerHelper.warning('Subscription checkout cancelled or failed.');
    Get.back();
  }
}
