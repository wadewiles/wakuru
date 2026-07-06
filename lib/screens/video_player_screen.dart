import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:webview_flutter/webview_flutter.dart';
import '../services/api_service.dart';
import '../models/tv_show_model.dart';

// ─── Conditional import for web helper ───
import 'web_player_helper.dart' if (dart.library.html) 'web_player_helper.dart' if (dart.library.io) 'web_player_helper_stub.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String url;
  final String title;
  final bool isMovie;
  final int? tvId;
  final int? initialSeason;
  final int? initialEpisode;

  const VideoPlayerScreen({
    super.key,
    required this.url,
    required this.title,
    this.isMovie = true,
    this.tvId,
    this.initialSeason,
    this.initialEpisode,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late int _currentSeason;
  late int _currentEpisode;
  List<Season> _seasons = [];
  bool _isLoadingSeasons = true;
  bool _isLoadingPlayer = true;
  bool _hasError = false;

  // ─── WebView for mobile ───
  WebViewController? _webViewController;

  // ─── Web-specific fields ───
  dynamic _iframeElement;
  String _viewType = '';
  int _viewIdCounter = 0;
  late String _currentUrl;

  // ─── Fallback provider system ───
  int _currentProviderIndex = 0;
  Timer? _timeoutTimer;

  final List<Map<String, String>> _providers = [
    {'name': 'VidKing', 'base': 'https://www.vidking.net'},
    {'name': 'Aether', 'base': 'https://embed.aether.mom'},
    {'name': 'PrimeSrc', 'base': 'https://primesrc.com'},
    {'name': 'Rive', 'base': 'https://rivestream.net'},
    {'name': 'VidSrc', 'base': 'https://vidsrc.to'},
  ];

  @override
  void initState() {
    super.initState();
    _currentSeason = widget.initialSeason ?? 1;
    _currentEpisode = widget.initialEpisode ?? 1;
    _currentUrl = widget.url;

    if (widget.isMovie) {
      _initializePlayer();
    } else {
      _fetchSeasons();
    }
  }

  Future<void> _fetchSeasons() async {
    if (widget.tvId == null) return;
    setState(() => _isLoadingSeasons = true);
    try {
      final api = ApiService();
      final seasons = await api.getTVSeasons(widget.tvId!);
      setState(() {
        _seasons = seasons.where((s) => s.seasonNumber > 0).toList();
        _isLoadingSeasons = false;
        if (_seasons.isNotEmpty) {
          if (!_seasons.any((s) => s.seasonNumber == _currentSeason)) {
            _currentSeason = _seasons.first.seasonNumber;
          }
          final seasonObj = _seasons.firstWhere((s) => s.seasonNumber == _currentSeason);
          if (_currentEpisode > seasonObj.episodeCount) {
            _currentEpisode = 1;
          }
        }
        _updateUrl();
        _initializePlayer();
      });
    } catch (e) {
      setState(() {
        _isLoadingSeasons = false;
        _hasError = true;
      });
    }
  }

  // ─── Build URL for the current provider ───
  void _updateUrl() {
    final provider = _providers[_currentProviderIndex];
    final base = provider['base']!;

    if (widget.isMovie) {
      // Movie URL
      if (base.contains('vidking.net')) {
        _currentUrl = '$base/embed/movie/${widget.tvId}?color=0dcaf0&autoPlay=true';
      } else if (base.contains('aether.mom')) {
        _currentUrl = '$base/embed/tmdb-movie-${widget.tvId}';
      } else if (base.contains('primesrc.com')) {
        _currentUrl = '$base/embed/movie/${widget.tvId}';
      } else if (base.contains('rivestream.net')) {
        _currentUrl = '$base/embed/movie/${widget.tvId}';
      } else if (base.contains('vidsrc.to')) {
        _currentUrl = '$base/embed/movie/${widget.tvId}';
      } else {
        _currentUrl = '$base/${widget.tvId}';
      }
    } else {
      // TV URL
      if (base.contains('vidking.net')) {
        _currentUrl = '$base/embed/tv/${widget.tvId}/$_currentSeason/$_currentEpisode?color=0dcaf0&autoPlay=true&nextEpisode=true&episodeSelector=true';
      } else if (base.contains('aether.mom')) {
        _currentUrl = '$base/embed/tmdb-tv-${widget.tvId}/$_currentSeason/$_currentEpisode';
      } else if (base.contains('primesrc.com')) {
        _currentUrl = '$base/embed/tv/${widget.tvId}/$_currentSeason/$_currentEpisode';
      } else if (base.contains('rivestream.net')) {
        _currentUrl = '$base/embed/tv/${widget.tvId}/$_currentSeason/$_currentEpisode';
      } else if (base.contains('vidsrc.to')) {
        _currentUrl = '$base/embed/tv/${widget.tvId}/$_currentSeason/$_currentEpisode';
      } else {
        _currentUrl = '$base/${widget.tvId}/$_currentSeason/$_currentEpisode';
      }
    }
  }

  void _initializePlayer() {
    if (kIsWeb) {
      _setupWebIframe();
    } else {
      _setupMobileWebView();
    }
  }

  // ─── Web-specific setup ───
  void _setupWebIframe() {
    final result = createWebIframe(_currentUrl, widget.tvId ?? 0, _viewIdCounter);
    _iframeElement = result.iframe;
    _viewType = result.viewType;
    _viewIdCounter++;

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isLoadingPlayer = false);
    });
  }

  // ─── Mobile WebView setup with fallback support ───
  void _setupMobileWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setUserAgent(
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
        'AppleWebKit/537.36 (KHTML, like Gecko) '
        'Chrome/120.0.0.0 Safari/537.36',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (progress >= 100 && mounted) {
              setState(() => _isLoadingPlayer = false);
            }
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoadingPlayer = true;
                _hasError = false;
              });
            }
            _startTimeoutTimer();
          },
          onPageFinished: (String url) {
            _cancelTimeoutTimer();
            if (mounted) setState(() => _isLoadingPlayer = false);
          },
          onHttpError: (HttpResponseError error) {
            _handleError('HTTP error: $error');
          },
          onWebResourceError: (WebResourceError error) {
            _handleError('Resource error: ${error.errorCode}');
          },
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.parse(request.url);
            final host = uri.host.toLowerCase();
            // Allow all hosts used by our providers
            if (host.contains('vidking.net') ||
                host.contains('aether.mom') ||
                host.contains('primesrc.com') ||
                host.contains('rivestream.net') ||
                host.contains('vidsrc.to') ||
                host.isEmpty ||
                uri.scheme == 'http' ||
                uri.scheme == 'https') {
              return NavigationDecision.navigate;
            } else {
              return NavigationDecision.prevent;
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_currentUrl));
  }

  // ─── Timeout handling ───
  void _startTimeoutTimer() {
    _cancelTimeoutTimer();
    _timeoutTimer = Timer(const Duration(seconds: 15), () {
      _handleError('Timeout');
    });
  }

  void _cancelTimeoutTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
  }

  // ─── Error handler with fallback ───
  void _handleError(String error) {
    _cancelTimeoutTimer();
    if (!mounted) return;

    debugPrint('⚠️ Provider ${_providers[_currentProviderIndex]['name']} failed: $error');

    // Try next provider if available
    if (_currentProviderIndex < _providers.length - 1) {
      _currentProviderIndex++;
      debugPrint('🔄 Trying next provider: ${_providers[_currentProviderIndex]['name']}');
      _updateUrl();
      _webViewController?.loadRequest(Uri.parse(_currentUrl));
      // Keep loading state true – user sees spinner while switching
    } else {
      // All providers exhausted
      setState(() {
        _hasError = true;
        _isLoadingPlayer = false;
      });
      debugPrint('❌ All providers failed');
    }
  }

  void _reloadPlayer() {
    // Reset to first provider on manual retry
    _currentProviderIndex = 0;
    setState(() {
      _isLoadingPlayer = true;
      _hasError = false;
    });
    _updateUrl();
    if (kIsWeb) {
      _setupWebIframe();
      setState(() {});
    } else {
      _webViewController?.loadRequest(Uri.parse(_currentUrl));
    }
  }

  void _onSeasonSelected(int season) {
    if (season == _currentSeason) return;
    final _ = _seasons.firstWhere((s) => s.seasonNumber == season);
    setState(() {
      _currentSeason = season;
      _currentEpisode = 1;
    });
    _reloadPlayer();
  }

  void _onEpisodeSelected(int episode) {
    if (episode == _currentEpisode) return;
    setState(() {
      _currentEpisode = episode;
    });
    _reloadPlayer();
  }

  String _getTitle() {
    if (widget.isMovie) return widget.title;
    return 'S$_currentSeason E$_currentEpisode • ${widget.title}';
  }

  @override
  void dispose() {
    _cancelTimeoutTimer();
    if (kIsWeb) {
      disposeWebIframe(_iframeElement);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // ─── Web or Mobile player ───
                if (kIsWeb)
                  HtmlElementView(
                    viewType: _viewType,
                    key: ValueKey(_viewType),
                  )
                else if (_webViewController != null)
                  WebViewWidget(controller: _webViewController!)
                else
                  const Center(child: CircularProgressIndicator()),

                // ─── Loading overlay ───
                if (_isLoadingPlayer)
                  Container(
                    color: Colors.black,
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.blue),
                    ),
                  ),

                // ─── Error overlay ───
                if (_hasError)
                  Container(
                    color: Colors.black,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load video',
                            style: TextStyle(color: Colors.grey[400], fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'All video providers are currently unavailable.\nPlease try again later.',
                            style: TextStyle(color: Colors.grey[500], fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _reloadPlayer,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (!widget.isMovie) _buildTVControls(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ─── TV Controls ───
  Widget _buildTVControls() {
    if (_isLoadingSeasons) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: CircularProgressIndicator(color: Colors.blue),
        ),
      );
    }
    if (_seasons.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          'No seasons available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final currentSeasonObj = _seasons.firstWhere(
      (s) => s.seasonNumber == _currentSeason,
      orElse: () => _seasons.first,
    );
    final episodeCount = currentSeasonObj.episodeCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border(
          top: BorderSide(color: Colors.grey[800]!, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _seasons.length,
              itemBuilder: (context, index) {
                final season = _seasons[index].seasonNumber;
                final isSelected = season == _currentSeason;
                return GestureDetector(
                  onTap: () => _onSeasonSelected(season),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue : Colors.grey[800],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey[600]!,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Season $season',
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[300],
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: episodeCount,
              itemBuilder: (context, index) {
                final ep = index + 1;
                final isSelected = ep == _currentEpisode;
                return GestureDetector(
                  onTap: () => _onEpisodeSelected(ep),
                  child: Container(
                    width: 40,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue : Colors.grey[800],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey[600]!,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$ep',
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[300],
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}