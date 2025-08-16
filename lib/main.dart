import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';

import 'ad_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Group Godown',
      debugShowCheckedModeBanner: false,
      home: WebViewWithAds(),
    );
  }
}

class WebViewWithAds extends StatefulWidget {
  const WebViewWithAds({super.key});

  @override
  _WebViewWithAdsState createState() => _WebViewWithAdsState();
}

class _WebViewWithAdsState extends State<WebViewWithAds> {
  late final WebViewController _controller;
  late BannerAd _topBannerAd;
  late BannerAd _bottomBannerAd;
  InterstitialAd? _interstitialAd;
  int _clickCount = 0;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) => _showInterstitialAdIfNeeded(),
        ),
      )
      ..loadRequest(Uri.parse('https://www.groupgodown.com/'));

    _loadTopBannerAd();
    _loadBottomBannerAd();
    _loadInterstitialAd();

    Future.delayed(Duration(seconds: 2), () {
      _interstitialAd?.show();
    });
  }

  void _loadTopBannerAd() {
    _topBannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(),
    )..load();
  }

  void _loadBottomBannerAd() {
    _bottomBannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void _showInterstitialAdIfNeeded() {
    _clickCount++;
    if (_clickCount % 5 == 0 && _interstitialAd != null) {
      _interstitialAd?.show();
      _loadInterstitialAd();
    }
  }

  @override
  void dispose() {
    _topBannerAd.dispose();
    _bottomBannerAd.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _shareApp() {
    Share.share('Check out this group sharing website: https://www.groupgodown.com/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Group Godown'),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(
            height: _topBannerAd.size.height.toDouble(),
            width: _topBannerAd.size.width.toDouble(),
            child: AdWidget(ad: _topBannerAd),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
              ),
              child: WebViewWidget(controller: _controller),
            ),
          ),
          SizedBox(
            height: _bottomBannerAd.size.height.toDouble(),
            width: _bottomBannerAd.size.width.toDouble(),
            child: AdWidget(ad: _bottomBannerAd),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: CircularNotchedRectangle(),
        notchMargin: 6,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.home, color: Colors.green),
                onPressed: () => _controller.loadRequest(Uri.parse('https://www.groupgodown.com/')),
              ),
              IconButton(
                icon: Icon(Icons.share, color: Colors.green),
                onPressed: _shareApp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
