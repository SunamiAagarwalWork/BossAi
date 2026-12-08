import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../constants/app_content.dart';

/// Layout metrics for each section registered with [ScrollEngine].
class SectionBounds {
  const SectionBounds({
    required this.startY,
    required this.height,
  });

  final double startY;
  final double height;

  double get endY => startY + height;
}

/// Central scroll-progress engine.
///
/// Exposes:
/// - [rawOffset] for jitter-free sticky/pinned positioning.
/// - [smoothedOffset] with gentle frame-rate-independent inertia for animations.
/// - [progressFor] returning a smooth `0.0..1.0` progress value per [SectionId].
/// - [scrollVelocity] driving the upward-traveling vertical light beams.
class ScrollEngine extends ChangeNotifier {
  ScrollEngine({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_onTick);
  }

  final ScrollController scrollController = ScrollController();
  late final Ticker _ticker;

  final Map<SectionId, SectionBounds> _bounds = {};
  double _viewportHeight = 800;
  double _rawOffset = 0;
  double _smoothedOffset = 0;
  double _scrollVelocity = 0;
  Duration _lastElapsed = Duration.zero;
  bool _disableAnimations = false;
  bool _disposed = false;
  bool _attached = false;

  double get rawOffset => _rawOffset;
  double get smoothedOffset => _disableAnimations ? _rawOffset : _smoothedOffset;
  double get viewportHeight => _viewportHeight;
  double get scrollVelocity => _disableAnimations ? 0.0 : _scrollVelocity;
  bool get disableAnimations => _disableAnimations;
  bool get isNavbarElevated => _rawOffset > 28.0;

  /// Active [ScrollPosition] only when attached to a single scrollable that
  /// has computed pixels and content dimensions (`maxScrollExtent`).
  ScrollPosition? get _activePosition {
    if (_disposed || !scrollController.hasClients) return null;
    if (scrollController.positions.length != 1) return null;
    final position = scrollController.position;
    if (!position.hasPixels || !position.hasContentDimensions) return null;
    return position;
  }

  /// Whether the underlying [ScrollController] has laid-out scroll dimensions.
  bool get hasScrollDimensions => _activePosition != null;

  void attach() {
    if (_disposed || _attached) return;
    _attached = true;
    scrollController.addListener(_onScroll);
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void updateEnvironment({
    required double viewportHeight,
    required bool disableAnimations,
  }) {
    final safeViewportHeight = math.max(320.0, viewportHeight);
    final changed = (_viewportHeight - safeViewportHeight).abs() > 0.5 ||
        _disableAnimations != disableAnimations;
    _viewportHeight = safeViewportHeight;
    _disableAnimations = disableAnimations;
    if (_disableAnimations) {
      _smoothedOffset = _rawOffset;
      _scrollVelocity = 0;
    }
    if (changed && !_disposed) {
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!_disposed) {
            notifyListeners();
          }
        });
      } else {
        notifyListeners();
      }
    }
  }

  /// Registers the vertical layout bounds of a section.
  void registerBounds(SectionId id, double startY, double height) {
    final existing = _bounds[id];
    if (existing != null &&
        (existing.startY - startY).abs() < 0.5 &&
        (existing.height - height).abs() < 0.5) {
      return;
    }
    _bounds[id] = SectionBounds(startY: startY, height: height);
  }

  SectionBounds? boundsOf(SectionId id) => _bounds[id];

  void _onScroll() {
    final position = _activePosition;
    if (position == null) return;
    final maxExtent = math.max(0.0, position.maxScrollExtent);
    _rawOffset = position.pixels.clamp(0.0, maxExtent);
    if (_disableAnimations) {
      _smoothedOffset = _rawOffset;
      notifyListeners();
    }
  }

  void _onTick(Duration elapsed) {
    if (_disposed) return;
    final dtSeconds = _lastElapsed == Duration.zero
        ? 1 / 60
        : ((elapsed - _lastElapsed).inMicroseconds / 1000000.0)
            .clamp(0.001, 0.05);
    _lastElapsed = elapsed;

    if (_disableAnimations) return;

    final delta = _rawOffset - _smoothedOffset;
    if (delta.abs() < 0.05 && _scrollVelocity.abs() < 0.05) {
      if (_smoothedOffset != _rawOffset || _scrollVelocity != 0) {
        _smoothedOffset = _rawOffset;
        _scrollVelocity = 0;
        notifyListeners();
      }
      return;
    }

    // Frame-rate-independent exponential smoothing for silky inertia.
    final smoothingFactor = 1.0 - math.exp(-10.5 * dtSeconds);
    final nextSmoothed = _smoothedOffset + delta * smoothingFactor;
    _scrollVelocity = (nextSmoothed - _smoothedOffset) / dtSeconds;
    _smoothedOffset = nextSmoothed;
    notifyListeners();
  }

  /// Normalized 0.0..1.0 scroll progress for a given section.
  ///
  /// - For [SectionId.hero], 0.0 at top -> 1.0 once scrolled one viewport down.
  /// - For [SectionId.threeLayers], 0.0 at pin start -> 1.0 at pin end.
  /// - For standard sections, 0.0 as top enters bottom 85% of viewport ->
  ///   1.0 as section settles into full view (reverses smoothly on scroll up).
  double progressFor(SectionId id) {
    if (_disableAnimations) return 1.0;
    final b = _bounds[id];
    if (b == null) return id == SectionId.hero ? 0.0 : 0.0;

    if (id == SectionId.hero) {
      final span = math.max(1.0, b.height * 0.85);
      return (smoothedOffset / span).clamp(0.0, 1.0);
    }

    if (id == SectionId.threeLayers) {
      final pinTravel = math.max(1.0, b.height - _viewportHeight);
      return ((smoothedOffset - b.startY) / pinTravel).clamp(0.0, 1.0);
    }

    final enterStart = b.startY - _viewportHeight * 0.88;
    final enterEnd = b.startY - _viewportHeight * 0.18;
    final span = math.max(1.0, enterEnd - enterStart);
    return ((smoothedOffset - enterStart) / span).clamp(0.0, 1.0);
  }

  /// Extended 0.0..1.0 progress across the full transit of a section.
  double transitProgressFor(SectionId id) {
    if (_disableAnimations) return 1.0;
    final b = _bounds[id];
    if (b == null) return 0.0;
    final start = b.startY - _viewportHeight * 0.55;
    final end = b.startY + b.height * 0.35;
    final span = math.max(1.0, end - start);
    return ((smoothedOffset - start) / span).clamp(0.0, 1.0);
  }

  /// Exact vertical translation for the pinned Three Layers stage using [rawOffset]
  /// so the pinned viewport frame remains rock-solid without elastic bounce.
  double pinnedOffsetFor(SectionId id) {
    final b = _bounds[id];
    if (b == null) return 0.0;
    final maxTravel = math.max(0.0, b.height - _viewportHeight);
    return (_rawOffset - b.startY).clamp(0.0, maxTravel);
  }

  /// Overall document progress `0.0..1.0` for the left-edge sparkle rail.
  double get overallProgress {
    final position = _activePosition;
    if (position == null) return 0.0;
    final maxExtent = position.maxScrollExtent;
    if (!maxExtent.isFinite || maxExtent <= 0) return 0.0;
    return (smoothedOffset / maxExtent).clamp(0.0, 1.0);
  }

  /// Smoothly scrolls to the requested [SectionId].
  Future<void> scrollToSection(SectionId id) async {
    final position = _activePosition;
    if (position == null) return;
    final b = _bounds[id];
    if (b == null) return;
    final target = id == SectionId.hero ? 0.0 : b.startY;
    final maxExtent = math.max(0.0, position.maxScrollExtent);
    await scrollController.animateTo(
      target.clamp(0.0, maxExtent),
      duration: _disableAnimations
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker.dispose();
    if (_attached) {
      scrollController.removeListener(_onScroll);
      _attached = false;
    }
    scrollController.dispose();
    super.dispose();
  }
}
