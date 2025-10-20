import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class WebViewScreen extends StatefulWidget {
  @override
  _WebViewScreenState createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  final String websiteUrl = 'https://megastarnutrition.com';
  
  InAppWebViewController? webViewController;
  double progress = 0;
  bool isOnline = true;
  bool canGoBack = false;

  @override
  void initState() {
    super.initState();
    checkConnectivity();
  }

  Future<void> checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      isOnline = connectivityResult != ConnectivityResult.none;
    });

    // Listen to connectivity changes
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      setState(() {
        isOnline = result != ConnectivityResult.none;
      });
      if (isOnline && webViewController != null) {
        webViewController!.reload();
      }
    });
  }

  Future<bool> _onWillPop() async {
    if (canGoBack && webViewController != null) {
      webViewController!.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Progress bar
              if (progress < 1.0)
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              
              // WebView or No Internet Screen
              Expanded(
                child: isOnline
                    ? InAppWebView(
                        initialUrlRequest: URLRequest(
                          url: WebUri(websiteUrl),
                        ),
                        initialSettings: InAppWebViewSettings(
                          javaScriptEnabled: true,
                          domStorageEnabled: true,
                          databaseEnabled: true,
                          useHybridComposition: true,
                          allowFileAccess: true,
                          allowContentAccess: true,
                          mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                        ),
                        onWebViewCreated: (controller) {
                          webViewController = controller;
                        },
                        onLoadStart: (controller, url) {
                          setState(() {
                            progress = 0;
                          });
                        },
                        onLoadStop: (controller, url) async {
                          setState(() {
                            progress = 1.0;
                          });
                          canGoBack = await controller.canGoBack();
                        },
                        onProgressChanged: (controller, progress) {
                          setState(() {
                            this.progress = progress / 100;
                          });
                        },
                        shouldOverrideUrlLoading: (controller, navigationAction) async {
                          var uri = navigationAction.request.url!;
                          
                          // Handle external links (email, phone, etc.)
                          if (uri.scheme == 'mailto' || uri.scheme == 'tel' || uri.scheme == 'sms') {
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                              return NavigationActionPolicy.CANCEL;
                            }
                          }
                          
                          // Handle file downloads
                          if (uri.path.endsWith('.pdf') || 
                              uri.path.endsWith('.doc') || 
                              uri.path.endsWith('.zip')) {
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                              return NavigationActionPolicy.CANCEL;
                            }
                          }
                          
                          return NavigationActionPolicy.ALLOW;
                        },
                        onReceivedError: (controller, request, error) {
                          // Handle errors
                          print('Error: ${error.description}');
                        },
                      )
                    : _buildNoInternetScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoInternetScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wifi_off,
            size: 100,
            color: Colors.grey,
          ),
          SizedBox(height: 20),
          Text(
            'No Internet Connection',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Please check your internet connection',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              checkConnectivity();
            },
            child: Text('Retry'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}