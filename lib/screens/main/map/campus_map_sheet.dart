import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smooth_sheets/smooth_sheets.dart';
import 'package:tattoo/utils/app_sheet_physics.dart';

class CampusMapControls extends StatelessWidget {
  const CampusMapControls({
    super.key,
    required this.controller,
    required this.bar,
    this.sheet,
    this.shortcuts,
    this.sidePanelWidth,
  });

  /// Window width from which the sheet becomes a side panel.
  static const sidePanelBreakpoint = 720.0;

  /// Returns the side panel width for a map [width], or null for a bottom sheet.
  static double? sidePanelWidthFor(double width) =>
      width >= sidePanelBreakpoint ? (width * 0.4).clamp(320.0, 420.0) : null;

  final SheetController controller;
  final Widget bar;
  final Widget? sheet;
  final Widget? shortcuts;

  /// Width of the left side panel, or null when the sheet rises from below.
  ///
  /// With a side panel, the toolbar stays at the bottom right and does not
  /// follow the panel.
  final double? sidePanelWidth;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomMultiChildLayout(
      delegate: _ControlsLayout(controller, sidePanelWidth),
      children: [
        if (sheet case final sheet?)
          LayoutId(
            id: _Control.sheet,
            child: ClipRect(
              child: sidePanelWidth == null
                  ? sheet
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(width: sidePanelWidth, child: sheet),
                    ),
            ),
          ),
        LayoutId(id: _Control.bar, child: bar),
        if (shortcuts case final shortcuts?)
          LayoutId(
            id: _Control.shortcuts,
            child: sidePanelWidth != null
                ? shortcuts
                : ListenableBuilder(
                    listenable: controller,
                    child: shortcuts,
                    builder: (context, child) {
                      final metrics = sheet == null ? null : controller.metrics;
                      final half = metrics == null
                          ? 0.0
                          : CampusMapSheet.browse.resolve(metrics);
                      final opacity = metrics == null || half <= 0
                          ? 1.0
                          : (1 - metrics.offset / half).clamp(0.0, 1.0);
                      return ExcludeFocus(
                        excluding: opacity == 0,
                        child: IgnorePointer(
                          ignoring: opacity == 0,
                          child: Opacity(opacity: opacity, child: child),
                        ),
                      );
                    },
                  ),
          ),
      ],
    ),
  );
}

enum _Control { bar, sheet, shortcuts }

class _ControlsLayout extends MultiChildLayoutDelegate {
  _ControlsLayout(this.controller, this.sidePanelWidth)
    : super(relayout: controller);

  final SheetController controller;
  final double? sidePanelWidth;

  @override
  void performLayout(Size size) {
    const sideMargin = 16.0;
    const gap = 8.0;
    if (sidePanelWidth case final panelWidth?) {
      _layoutWithSidePanel(size, panelWidth, sideMargin, gap);
      return;
    }
    final controlConstraints = BoxConstraints.tightFor(
      width: math.max(0, size.width - 2 * sideMargin),
    );
    final bar = layoutChild(_Control.bar, controlConstraints);
    var barBottom = size.height - 12;
    if (hasChild(_Control.sheet)) {
      layoutChild(_Control.sheet, BoxConstraints.tight(size));
      positionChild(_Control.sheet, Offset.zero);
      final offset = (controller.metrics?.offset ?? 0).clamp(0, size.height);
      barBottom = math.min(barBottom, size.height - gap - offset);
    }
    final barTop = barBottom - bar.height;
    positionChild(
      _Control.bar,
      Offset(sideMargin, barTop),
    );
    if (hasChild(_Control.shortcuts)) {
      final shortcuts = layoutChild(_Control.shortcuts, controlConstraints);
      positionChild(
        _Control.shortcuts,
        Offset(sideMargin, barTop - gap - shortcuts.height),
      );
    }
  }

  void _layoutWithSidePanel(
    Size size,
    double panelWidth,
    double sideMargin,
    double gap,
  ) {
    if (hasChild(_Control.sheet)) {
      layoutChild(_Control.sheet, BoxConstraints.tight(size));
      positionChild(_Control.sheet, Offset.zero);
    }
    // The toolbar keeps its place whether or not the panel is open.
    final width = math.max(
      0.0,
      math.min(_toolbarMaxWidth, size.width - panelWidth - 3 * sideMargin),
    );
    final bar = layoutChild(
      _Control.bar,
      BoxConstraints.tightFor(width: width),
    );
    final barTop = size.height - 12 - bar.height;
    final left = size.width - sideMargin - width;
    positionChild(_Control.bar, Offset(left, barTop));
    if (hasChild(_Control.shortcuts)) {
      final shortcuts = layoutChild(
        _Control.shortcuts,
        BoxConstraints.tightFor(width: width),
      );
      positionChild(
        _Control.shortcuts,
        Offset(left, barTop - gap - shortcuts.height),
      );
    }
  }

  static const _toolbarMaxWidth = 480.0;

  @override
  bool shouldRelayout(_ControlsLayout oldDelegate) =>
      controller != oldDelegate.controller ||
      sidePanelWidth != oldDelegate.sidePanelWidth;
}

class CampusMapSheet extends StatefulWidget {
  const CampusMapSheet({
    super.key,
    required this.controller,
    required this.onDismissed,
    this.onDragStart,
    this.slivers = const [],
    this.selectedRow,
    this.facilityList,
    this.listScope,
    this.initialOffset = choices,
  });

  static const browse = _BrowseSheetOffset();
  static const choices = _BrowseSheetOffset(expandOnShortScreen: true);
  static const compact = _CompactSheetOffset();
  static const closed = SheetOffset(0);
  static const full = SheetOffset(1);
  static const _physics = AppSheetPhysics();
  static const _compactHeight = 120.0;
  static const _minimumStopGap = 96.0;

  final SheetController controller;
  final VoidCallback onDismissed;
  final VoidCallback? onDragStart;
  final List<Widget> slivers;
  final GlobalKey? selectedRow;
  final Widget? facilityList;
  final Object? listScope;
  final SheetOffset initialOffset;

  static Future<void> moveTo(
    SheetController controller,
    SheetOffset target, {
    required bool animate,
  }) async {
    if (controller.metrics case final metrics?
        when (target.resolve(metrics) - metrics.offset).abs() > 0.5) {
      await controller.animateTo(
        target,
        duration: Duration(milliseconds: animate ? 280 : 1),
        curve: Curves.easeOutSine,
      );
    }
  }

  static bool isCompact(SheetMetrics metrics) {
    final minimum = compact.resolve(metrics);
    return metrics.offset <= minimum + 0.5;
  }

  static double _half(ViewportLayout layout) =>
      layout.contentBaseline + layout.contentSize.height / 2;

  static bool _hasHalf(ViewportLayout layout) =>
      _half(layout) - compact.resolve(layout) >= _minimumStopGap;

  /// How much of the half stop remains, from 0 (gone) to 1 (fully available).
  ///
  /// The half stop fades out as the viewport shrinks, for example under the
  /// software keyboard, so that the sheet glides to its fallback stop along
  /// with the keyboard instead of jumping once there is too little room.
  static double _halfWeight(ViewportLayout layout) =>
      ((_half(layout) - compact.resolve(layout)) / _minimumStopGap).clamp(
        0.0,
        1.0,
      );

  static double _collapseStart(ViewportLayout layout) =>
      _hasHalf(layout) ? _half(layout) : full.resolve(layout);

  @override
  State<CampusMapSheet> createState() => _CampusMapSheetState();
}

class _CampusMapSheetState extends State<CampusMapSheet> {
  bool _hasOpened = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final handle = theme.bottomSheetTheme.dragHandleSize ?? const Size(32, 4);
    final onDismissed = widget.onDismissed;
    return NotificationListener<SheetNotification>(
      onNotification: (notification) {
        if (notification is SheetDragStartNotification) {
          widget.onDragStart?.call();
        }
        if (notification.metrics.offset > 0.5) _hasOpened = true;
        if (_hasOpened &&
            notification.metrics.offset <= 0.5 &&
            (notification is SheetUpdateNotification ||
                notification is SheetDragEndNotification ||
                notification is SheetDragCancelNotification)) {
          // A layout change can also send a notification during a frame.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (widget.controller.value ?? 0) <= 0.5) {
              onDismissed();
            }
          });
          WidgetsBinding.instance.ensureVisualUpdate();
        }
        return false;
      },
      child: SheetViewport(
        child: Sheet(
          controller: widget.controller,
          physics: CampusMapSheet._physics,
          initialOffset: widget.initialOffset,
          snapGrid: const _CampusMapSnapGrid(),
          // smooth_sheets' MaterialSheetDecoration wraps flutter/material's
          // Material, which material_ui widgets (e.g. ListTile) can't find as
          // an ink ancestor. Provide a material_ui Material instead.
          decoration: SheetDecorationBuilder(
            size: SheetSize.stretch,
            builder: (context, child) => Material(
              color:
                  theme.bottomSheetTheme.backgroundColor ??
                  theme.colorScheme.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              elevation: 4,
              clipBehavior: .antiAlias,
              child: child,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                SizedBox(
                  height: math.min(
                    kMinInteractiveDimension,
                    constraints.maxHeight,
                  ),
                  child: Center(
                    child: Container(
                      width: handle.width,
                      height: handle.height,
                      decoration: BoxDecoration(
                        color:
                            theme.bottomSheetTheme.dragHandleColor ??
                            theme.colorScheme.onSurfaceVariant,
                        borderRadius: BorderRadius.circular(handle.height / 2),
                      ),
                    ),
                  ),
                ),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() => ListenableBuilder(
    listenable: widget.controller,
    child: widget.facilityList,
    builder: (context, facilityList) {
      final metrics = widget.controller.metrics;
      final visibleHeight = metrics?.offset ?? 0;
      final compact = metrics == null
          ? 0.0
          : CampusMapSheet.compact.resolve(metrics);
      final start = metrics == null
          ? 0.0
          : CampusMapSheet._collapseStart(metrics);
      final progress = start <= compact
          ? 1.0
          : ((start - visibleHeight) / (start - compact)).clamp(0.0, 1.0);
      return Align(
        alignment: .topCenter,
        child: SizedBox(
          height: math.max(0, visibleHeight - kMinInteractiveDimension),
          child: CustomScrollView(
            primary: false,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (facilityList == null) ...[
                ...widget.slivers,
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
              ] else
                _FacilityListSliver(
                  selectedRow: widget.selectedRow,
                  scope: widget.listScope,
                  collapseProgress: progress,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: facilityList,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _FacilityListSliver extends SingleChildRenderObjectWidget {
  const _FacilityListSliver({
    required this.selectedRow,
    required this.scope,
    required this.collapseProgress,
    required super.child,
  });

  final GlobalKey? selectedRow;
  final Object? scope;
  final double collapseProgress;

  @override
  _RenderFacilityListSliver createRenderObject(BuildContext context) =>
      _RenderFacilityListSliver(selectedRow, scope, collapseProgress);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFacilityListSliver renderObject,
  ) {
    renderObject.update(selectedRow, scope, collapseProgress);
  }
}

class _RenderFacilityListSliver extends RenderSliverToBoxAdapter {
  _RenderFacilityListSliver(this._selectedRow, this._scope, this._progress);

  GlobalKey? _selectedRow;
  Object? _scope;
  double _progress;
  double? _collapseFromOffset;
  double _collapseFromProgress = 0;
  double _previousProgress = 0;
  bool _selectionChanged = true;
  bool _resetOffset = false;

  void update(GlobalKey? selectedRow, Object? scope, double progress) {
    if (_selectedRow == selectedRow &&
        _scope == scope &&
        _progress == progress) {
      return;
    }
    _resetOffset |= _scope != scope;
    _selectionChanged |= _selectedRow != selectedRow;
    _selectedRow = selectedRow;
    _scope = scope;
    _progress = progress;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    final current = constraints.scrollOffset;
    double? target = _resetOffset ? 0.0 : null;
    if (_progress < _previousProgress || _selectionChanged || _resetOffset) {
      _collapseFromOffset = null;
    }
    if (_selectedRow?.currentContext?.findRenderObject()
        case final RenderBox row
        when row.attached &&
            _progress > 0 &&
            (_progress > _previousProgress || _selectionChanged)) {
      final selected = row.localToGlobal(Offset.zero, ancestor: child).dy;
      if (_collapseFromOffset == null) {
        _collapseFromOffset = target ?? current;
        _collapseFromProgress = _previousProgress;
      }
      final from = _collapseFromOffset!;
      final remaining = 1 - _collapseFromProgress;
      final progress = remaining <= 0
          ? 1.0
          : ((_progress - _collapseFromProgress) / remaining).clamp(0.0, 1.0);
      target = from + (selected - from) * progress;
    }
    _previousProgress = _progress;
    _selectionChanged = false;
    _resetOffset = false;
    if (target == null) return;
    final maxOffset = math.max(
      0.0,
      geometry!.scrollExtent - constraints.viewportMainAxisExtent,
    );
    final correction = target.clamp(0.0, maxOffset) - current;
    // Correct the scroll position during layout, preserving the sheet drag.
    if (correction.abs() > 0.5) {
      geometry = SliverGeometry(scrollOffsetCorrection: correction);
    }
  }
}

class _BrowseSheetOffset implements SheetOffset {
  const _BrowseSheetOffset({this.expandOnShortScreen = false});

  final bool expandOnShortScreen;

  @override
  double resolve(ViewportLayout layout) {
    final fallback =
        (expandOnShortScreen ? CampusMapSheet.full : CampusMapSheet.compact)
            .resolve(layout);
    // The snap grid offers only compact and full without a half stop, so a
    // blend toward half could settle on compact instead of the fallback.
    if (expandOnShortScreen && !CampusMapSheet._hasHalf(layout)) {
      return fallback;
    }
    final half = CampusMapSheet._half(layout);
    return fallback + (half - fallback) * CampusMapSheet._halfWeight(layout);
  }
}

class _CompactSheetOffset implements SheetOffset {
  const _CompactSheetOffset();

  @override
  double resolve(ViewportLayout layout) => math.min(
    CampusMapSheet.full.resolve(layout),
    layout.contentBaseline + CampusMapSheet._compactHeight,
  );
}

class _CampusMapSnapGrid implements SheetSnapGrid {
  const _CampusMapSnapGrid();

  static const _open = SheetSnapGrid(
    snaps: [CampusMapSheet.browse, CampusMapSheet.full],
  );
  static const _middle = SheetSnapGrid(
    snaps: [CampusMapSheet.compact, CampusMapSheet.browse],
  );
  static const _short = SheetSnapGrid(
    snaps: [CampusMapSheet.compact, CampusMapSheet.full],
  );
  static const _bottom = SheetSnapGrid(
    snaps: [CampusMapSheet.closed, CampusMapSheet.compact],
  );

  @override
  (SheetOffset, SheetOffset) getBoundaries(ViewportLayout layout) =>
      (CampusMapSheet.closed, CampusMapSheet.full);

  @override
  SheetOffset getSnapOffset(
    ViewportLayout layout,
    double offset,
    double velocity,
  ) {
    // A fling settles between the two stops surrounding the release point.
    final grid = switch (offset) {
      _ when offset < CampusMapSheet.compact.resolve(layout) => _bottom,
      _ when !CampusMapSheet._hasHalf(layout) => _short,
      _ when offset < CampusMapSheet._half(layout) => _middle,
      _ => _open,
    };
    return grid.getSnapOffset(layout, offset, velocity);
  }
}
