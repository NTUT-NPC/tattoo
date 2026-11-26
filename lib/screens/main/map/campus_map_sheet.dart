import 'dart:math' as math;

import 'package:flutter/physics.dart';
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
  });

  final SheetController controller;
  final Widget bar;
  final Widget? sheet;
  final Widget? shortcuts;

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _ControlsLayout(controller),
    children: [
      if (sheet case final sheet?)
        LayoutId(
          id: _Control.sheet,
          child: ClipRect(child: sheet),
        ),
      LayoutId(id: _Control.bar, child: bar),
      if (shortcuts case final shortcuts?)
        LayoutId(
          id: _Control.shortcuts,
          child: Visibility(
            visible: sheet == null,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: shortcuts,
          ),
        ),
    ],
  );
}

enum _Control { bar, sheet, shortcuts }

class _ControlsLayout extends MultiChildLayoutDelegate {
  _ControlsLayout(this.controller) : super(relayout: controller);

  final SheetController controller;

  @override
  void performLayout(Size size) {
    const sideMargin = 16.0;
    const gap = 8.0;
    final controlConstraints = BoxConstraints.tightFor(
      width: math.max(0, size.width - 2 * sideMargin),
    );
    final bar = layoutChild(_Control.bar, controlConstraints);
    var barBottom = size.height - 12;
    if (hasChild(_Control.shortcuts)) {
      final shortcuts = layoutChild(_Control.shortcuts, controlConstraints);
      positionChild(
        _Control.shortcuts,
        Offset(sideMargin, barBottom - shortcuts.height),
      );
      barBottom -= shortcuts.height + gap;
    }
    if (hasChild(_Control.sheet)) {
      final topClearance = math.min(size.height, bar.height + 2 * gap);
      final viewportHeight = size.height - topClearance;
      layoutChild(
        _Control.sheet,
        BoxConstraints.tight(Size(size.width, viewportHeight)),
      );
      positionChild(_Control.sheet, Offset(0, topClearance));
      // Keep the bar below the top edge even when the sheet overdrags.
      final offset = (controller.value ?? 0).clamp(0, viewportHeight);
      barBottom = math.min(barBottom, size.height - gap - offset);
    }
    positionChild(
      _Control.bar,
      Offset(sideMargin, math.max(0, barBottom - bar.height)),
    );
  }

  @override
  bool shouldRelayout(_ControlsLayout oldDelegate) =>
      controller != oldDelegate.controller;
}

class CampusMapSheet extends StatefulWidget {
  const CampusMapSheet({
    super.key,
    required this.controller,
    required this.onDismissed,
    required this.slivers,
    this.animateIn = true,
  });

  static const half = _HalfSheetOffset();
  static const closed = SheetOffset(0);
  static const _physics = AppSheetPhysics();

  final SheetController controller;
  final VoidCallback onDismissed;
  final List<Widget> slivers;
  final bool animateIn;

  static Future<void> moveTo(
    SheetController controller,
    SheetOffset target, {
    required bool animate,
  }) async {
    if (controller.metrics case final metrics?
        when (target.resolve(metrics) - metrics.offset).abs() > 0.5) {
      final simulation = SpringSimulation(_physics.spring, 0, 1, 0);
      await controller.animateTo(
        target,
        duration: Duration(milliseconds: animate ? 350 : 1),
        curve: _SheetSpringCurve(simulation),
      );
    }
  }

  @override
  State<CampusMapSheet> createState() => _CampusMapSheetState();
}

class _CampusMapSheetState extends State<CampusMapSheet> {
  bool _hasOpened = false;

  @override
  void initState() {
    super.initState();
    if (widget.animateIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !MediaQuery.disableAnimationsOf(context)) {
          CampusMapSheet.moveTo(
            widget.controller,
            CampusMapSheet.half,
            animate: true,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final handle = theme.bottomSheetTheme.dragHandleSize ?? const Size(32, 4);
    final animateIn =
        widget.animateIn && !MediaQuery.disableAnimationsOf(context);
    final onDismissed = widget.onDismissed;
    return NotificationListener<SheetNotification>(
      onNotification: (notification) {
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
          initialOffset: animateIn
              ? CampusMapSheet.closed
              : CampusMapSheet.half,
          snapGrid: const _CampusMapSnapGrid(),
          decoration: MaterialSheetDecoration(
            size: SheetSize.stretch,
            color:
                theme.bottomSheetTheme.backgroundColor ??
                theme.colorScheme.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            elevation: 4,
            clipBehavior: .antiAlias,
          ),
          scrollConfiguration: const SheetScrollConfiguration(),
          child: CustomScrollView(
            primary: true,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: Container(
                    width: handle.width,
                    height: handle.height,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color:
                          theme.bottomSheetTheme.dragHandleColor ??
                          theme.colorScheme.onSurfaceVariant,
                      borderRadius: BorderRadius.circular(handle.height / 2),
                    ),
                  ),
                ),
              ),
              ...widget.slivers,
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HalfSheetOffset implements SheetOffset {
  const _HalfSheetOffset();

  @override
  double resolve(ViewportLayout layout) =>
      math.min(
        layout.contentSize.height,
        math.max(112, layout.viewportSize.height / 2),
      ) +
      layout.contentBaseline;
}

class _CampusMapSnapGrid implements SheetSnapGrid {
  const _CampusMapSnapGrid();

  static const _full = SheetOffset(1);
  static const _open = SheetSnapGrid(snaps: [CampusMapSheet.half, _full]);
  static const _lower = SheetSnapGrid(
    snaps: [CampusMapSheet.closed, CampusMapSheet.half],
  );

  @override
  (SheetOffset, SheetOffset) getBoundaries(ViewportLayout layout) =>
      (CampusMapSheet.closed, _full);

  @override
  SheetOffset getSnapOffset(
    ViewportLayout layout,
    double offset,
    double velocity,
  ) {
    // A down fling above the halfway point settles at half. It can dismiss
    // only once the user drags past that point.
    final grid = offset < CampusMapSheet.half.resolve(layout) ? _lower : _open;
    return grid.getSnapOffset(layout, offset, velocity);
  }
}

class _SheetSpringCurve extends Curve {
  const _SheetSpringCurve(this.simulation);

  final SpringSimulation simulation;

  @override
  double transformInternal(double t) => simulation.x(t * 0.35);
}
