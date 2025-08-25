import 'package:flutter/foundation.dart';

class TelexMessage {
  final String id;
  final String content;
  final DateTime timestamp;

  TelexMessage({required this.id, required this.content, required this.timestamp});

  factory TelexMessage.fromJson(Map<String, dynamic> json) {
    return TelexMessage(
      id: json['id']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      timestamp: DateTime.parse(json['timestamp']?.toString() ?? DateTime.now().toString()),
    );
  }
}

class TelexResponse {
  final String raw;
  final TelexMessage parsed;

  TelexResponse({required this.raw, required this.parsed});

  factory TelexResponse.fromJson(Map<String, dynamic> json) {
    return TelexResponse(
      raw: json['raw']?.toString() ?? '',
      parsed: TelexMessage.fromJson(json['parsed'] ?? {}),
    );
  }
}

class TelexPageResponse {
  final List<TelexResponse> content;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;

  TelexPageResponse({
    required this.content,
    required this.currentPage,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
  });

  factory TelexPageResponse.fromJson(Map<String, dynamic> json) {
    List<TelexResponse> content = [];
    if (json['content'] is List) {
      content = (json['content'] as List)
          .map((item) => TelexResponse.fromJson(item))
          .toList();
    }

    return TelexPageResponse(
      content: content,
      currentPage: json['currentPage'] ?? 0,
      pageSize: json['pageSize'] ?? 0,
      totalElements: json['totalElements'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

class TelexModel with ChangeNotifier {
  List<TelexResponse> _telexes = [];
  bool _isLoading = false;
  int _currentPage = 0;
  bool _hasMore = true;
  String _error = '';

  List<TelexResponse> get telexes => _telexes;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String get error => _error;

  Future<void> loadTelexes(dynamic apiService, {bool refresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final pageToLoad = refresh ? 0 : _currentPage;
      final response = await apiService.getTelexes(pageToLoad, 20);
      final telexPage = TelexPageResponse.fromJson(response);

      if (refresh) {
        _telexes = telexPage.content;
      } else {
        _telexes.addAll(telexPage.content);
      }

      _hasMore = telexPage.currentPage < telexPage.totalPages - 1;
      _currentPage = telexPage.currentPage + 1;
    } catch (e) {
      _error = 'Failed to load telex data: $e';
      print('Error loading telexes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void refreshTelexes(dynamic apiService) {
    _currentPage = 0;
    _hasMore = true;
    loadTelexes(apiService, refresh: true);
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}