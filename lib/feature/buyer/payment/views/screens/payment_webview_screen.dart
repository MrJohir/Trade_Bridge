import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_webview_controller.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_webview_app_bar.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/robust_webview_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';

/// Payment webview screen for handling Stripe checkout
class PaymentWebviewScreen extends StatelessWidget {
  const PaymentWebviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PaymentWebviewController());

    // Get the checkout URL from arguments
    final String checkoutUrl = Get.arguments?['checkoutUrl'] ?? '';

    if (checkoutUrl.isEmpty) {
      AppLoggerHelper.error('No checkout URL provided to PaymentWebviewScreen');
      return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              const PaymentWebviewAppBar(),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.red2A,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Payment URL not found',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => Get.back(),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            const PaymentWebviewAppBar(),

            // Robust WebView Content
            Expanded(
              child: RobustWebViewWidget(
                url: checkoutUrl,
                onUrlChanged: (url) {
                  AppLoggerHelper.info('Payment URL changed: $url');
                  controller.checkPaymentStatus(url);
                },
                onLoadStart: () {
                  AppLoggerHelper.info('Payment page started loading');
                },
                onLoadFinish: () {
                  AppLoggerHelper.info('Payment page finished loading');
                },
                onError: (error) {
                  AppLoggerHelper.error('Payment WebView error: $error');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
