import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports a section's laid-out height whenever its layout size changes,
/// allowing [ScrollEngine] to compute exact vertical offsets across breakpoints.
class SectionSizeReporter extends SingleChildRenderObjectWidget {
  const SectionSizeReporter({
    super.key,
    required this.onSizeChanged,
    required super.child,
  });

  final ValueChanged<Size> onSizeChanged;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderSectionSizeReporter(onSizeChanged);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderSectionSizeReporter renderObject,
  ) {
    renderObject.onSizeChanged = onSizeChanged;
  }
}

class _RenderSectionSizeReporter extends RenderProxyBox {
  _RenderSectionSizeReporter(this.onSizeChanged);

  ValueChanged<Size> onSizeChanged;
  Size? _lastSize;

  @override
  void performLayout() {
    super.performLayout();
    if (_lastSize != size) {
      _lastSize = size;
      final measured = size;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!attached) return;
        onSizeChanged(measured);
      });
    }
  }
}
