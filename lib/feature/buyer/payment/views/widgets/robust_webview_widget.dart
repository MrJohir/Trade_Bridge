import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

/// A robust WebView widget that handles platform channel errors gracefully
class RobustWebViewWidget extends StatefulWidget {
  final String url;
  final Function(String)? onUrlChanged;
  final VoidCallback? onLoadStart;
  final VoidCallback? onLoadFinish;
  final Function(String)? onError;

  const RobustWebViewWidget({
    super.key,
    required this.url,
    this.onUrlChanged,
    this.onLoadStart,
    this.onLoadFinish,
    this.onError,
  });

  @override
  State<RobustWebViewWidget> createState() => _RobustWebViewWidgetState();
}

class _RobustWebViewWidgetState extends State<RobustWebViewWidget> {
  WebViewController? _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  int _retryAttempts = 0;
  final int _maxRetryAttempts = 3;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  /// Initialize WebView with progressive fallback strategy
  void _initializeWebView() async {
    try {
      AppLoggerHelper.info('Initializing RobustWebView for URL: ${widget.url}');

      // Wait for the widget to be fully mounted
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      await _createWebViewController();
    } catch (error) {
      AppLoggerHelper.error('RobustWebView initialization failed: $error');
      _handleWebViewError('Failed to initialize web browser');
    }
  }

  /// Create WebView controller with error handling
  Future<void> _createWebViewController() async {
    try {
      _controller = WebViewController();

      // Configure controller step by step with error handling
      await _configureController();

      // Load URL with error handling
      await _loadUrl();
    } catch (error) {
      AppLoggerHelper.error('WebView controller creation failed: $error');
      _retryWebViewInitialization();
    }
  }

  /// Configure WebView controller with minimal settings
  Future<void> _configureController() async {
    if (_controller == null) return;

    try {
      // Enable JavaScript
      await _controller!.setJavaScriptMode(JavaScriptMode.unrestricted);

      // Set navigation delegate
      await _controller!.setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            AppLoggerHelper.debug('WebView progress: $progress%');
          },
          onPageStarted: (String url) {
            AppLoggerHelper.info('Page started: $url');
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
              widget.onLoadStart?.call();
              widget.onUrlChanged?.call(url);
            }
          },
          onPageFinished: (String url) {
            AppLoggerHelper.info('Page finished: $url');
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
              widget.onLoadFinish?.call();
              widget.onUrlChanged?.call(url);
            }
          },
          onHttpError: (HttpResponseError error) {
            AppLoggerHelper.error('HTTP error: ${error.response?.statusCode}');
            _handleWebViewError(
              'Failed to load page (HTTP ${error.response?.statusCode})',
            );
          },
          onWebResourceError: (WebResourceError error) {
            AppLoggerHelper.error('Resource error: ${error.description}');
            _handleWebViewError('Page failed to load: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            AppLoggerHelper.debug('Navigation request: ${request.url}');
            return NavigationDecision.navigate;
          },
        ),
      );

      AppLoggerHelper.debug('WebView controller configured successfully');
    } catch (error) {
      AppLoggerHelper.warning('WebView configuration partially failed: $error');
      // Continue even if some configuration fails
    }
  }

  /// Load URL with error handling
  Future<void> _loadUrl() async {
    if (_controller == null) return;

    try {
      await _controller!.loadRequest(Uri.parse(widget.url));
      AppLoggerHelper.info('URL loaded successfully');

      if (mounted) {
        setState(() {
          _hasError = false;
          _retryAttempts = 0;
        });
      }
    } catch (error) {
      AppLoggerHelper.error('URL loading failed: $error');
      _retryWebViewInitialization();
    }
  }

  /// Handle WebView errors
  void _handleWebViewError(String message) {
    AppLoggerHelper.error('WebView error: $message');

    if (mounted) {
      setState(() {
        _hasError = true;
        _errorMessage = message;
        _isLoading = false;
      });
    }

    widget.onError?.call(message);
  }

  /// Retry WebView initialization with exponential backoff
  void _retryWebViewInitialization() {
    if (_retryAttempts >= _maxRetryAttempts) {
      _handleWebViewError('Unable to load web content after multiple attempts');
      return;
    }

    _retryAttempts++;
    AppLoggerHelper.info(
      'Retrying WebView initialization (attempt $_retryAttempts/$_maxRetryAttempts)',
    );

    // Exponential backoff: 1s, 2s, 4s
    final delay = Duration(seconds: (1 << (_retryAttempts - 1)));

    Future.delayed(delay, () {
      if (mounted) {
        setState(() {
          _hasError = false;
          _isLoading = true;
        });
        _initializeWebView();
      }
    });
  }

  /// Manually retry loading
  void _retryLoading() {
    setState(() {
      _hasError = false;
      _isLoading = true;
      _retryAttempts = 0;
    });
    _initializeWebView();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _buildErrorWidget();
    }

    if (_isLoading || _controller == null) {
      return _buildLoadingWidget();
    }

    try {
      return WebViewWidget(controller: _controller!);
    } catch (error) {
      AppLoggerHelper.error('WebViewWidget creation failed: $error');
      return _buildErrorWidget();
    }
  }

  /// Build loading widget
  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading payment page...'),
          SizedBox(height: 8),
          Text(
            'This may take a few moments',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  /// Build error widget with retry option
  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.red2A),
            const SizedBox(height: 16),
            Text(
              _errorMessage.isNotEmpty
                  ? _errorMessage
                  : 'Failed to load payment page',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Retry attempt: $_retryAttempts/$_maxRetryAttempts',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _retryAttempts < _maxRetryAttempts
                      ? _retryLoading
                      : null,
                  child: const Text('Retry'),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    AppLoggerHelper.debug('RobustWebView disposed');
    super.dispose();
  }
}
