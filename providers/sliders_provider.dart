import 'package:flutter/material.dart';
import '../models/slider_model.dart';
import '../services/sliders_service.dart';

class SlidersProvider extends ChangeNotifier {
  SlidersProvider({this.publicRead = false});

  final bool publicRead;
  final SlidersService _services = SlidersService();

  SliderModel? _slider;
  SliderModel? get slider => _slider;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadSlider(String systemName, {bool refresh = false}) async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🚀 SlidersProvider: Loading slider $systemName (refresh: $refresh)');
      final result = await _services.getSlider(
        systemName,
        refresh: refresh,
        publicRead: publicRead,
      );
      _slider = result;
      debugPrint('✅ SlidersProvider: Loaded ${(_slider?.slides ?? []).length} slides');
    } catch (e) {
      _error = 'Unable to load news and updates. Please try again.';
      debugPrint('❌ SlidersProvider Error loading slider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
