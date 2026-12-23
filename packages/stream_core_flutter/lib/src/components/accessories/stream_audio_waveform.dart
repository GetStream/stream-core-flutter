import 'dart:math' as math;
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../theme/components/stream_audio_waveform_theme.dart';
import '../../theme/stream_theme_extensions.dart';

const _kAudioWaveformSliderThumbWidth = 12.0;

/// {@template streamAudioWaveformSlider}
/// A widget that displays an audio waveform and allows the user to interact
/// with it using a slider.
/// {@endtemplate}
class StreamAudioWaveformSlider extends StatefulWidget {
  /// {@macro streamAudioWaveformSlider}
  const StreamAudioWaveformSlider({
    super.key,
    required this.waveform,
    this.onChangeStart,
    required this.onChanged,
    this.onChangeEnd,
    this.limit = 100,
    this.color,
    this.progress = 0,
    this.progressColor,
    this.minBarHeight,
    this.spacingRatio,
    this.heightScale,
    this.inverse = true,
    this.isActive = false,
    this.activeThumbColor,
    this.activeThumbBorderColor,
    this.idleThumbColor,
    this.idleThumbBorderColor,
  });

  /// The waveform data to be drawn.
  ///
  /// Note: The values should be between 0 and 1.
  final List<double> waveform;

  /// Called when the thumb starts being dragged.
  final ValueChanged<double>? onChangeStart;

  /// Called while the thumb is being dragged.
  final ValueChanged<double>? onChanged;

  /// Called when the thumb stops being dragged.
  final ValueChanged<double>? onChangeEnd;

  /// The color of the wave bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.color].
  final Color? color;

  /// The number of wave bars that will be draw in the screen. When the length
  /// of [waveform] is bigger than [limit] only the X last bars will be shown.
  ///
  /// Defaults to 100.
  final int limit;

  /// The progress of the audio track. Used to show the progress of the audio.
  ///
  /// Defaults to 0.
  final double progress;

  /// The color of the progressed wave bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.progressColor].
  final Color? progressColor;

  /// The minimum height of the bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.minBarHeight].
  final double? minBarHeight;

  /// The ratio of the spacing between the bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.spacingRatio].
  final double? spacingRatio;

  /// The scale of the height of the bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.heightScale].
  final double? heightScale;

  /// If true, the bars grow from right to left otherwise they grow from left
  /// to right.
  ///
  /// Defaults to true.
  final bool inverse;

  /// Whether the waveform slider is in an active (playing) state.
  ///
  /// When true, the thumb uses [activeThumbColor]. When false, the thumb
  /// uses [idleThumbColor].
  ///
  /// Defaults to false.
  final bool isActive;

  /// The color of the slider thumb when [isActive] is true.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.activeThumbColor].
  final Color? activeThumbColor;

  /// The border color of the slider thumb when [isActive] is true.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.activeThumbBorderColor].
  final Color? activeThumbBorderColor;

  /// The color of the slider thumb when [isActive] is false.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.idleThumbColor].
  final Color? idleThumbColor;

  /// The border color of the slider thumb when [isActive] is false.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.idleThumbBorderColor].
  final Color? idleThumbBorderColor;

  @override
  State<StreamAudioWaveformSlider> createState() => _StreamAudioWaveformSliderState();
}

class _StreamAudioWaveformSliderState extends State<StreamAudioWaveformSlider> {
  @override
  Widget build(BuildContext context) {
    final theme = StreamAudioWaveformTheme.of(context);
    final colorScheme = context.streamColorScheme;

    final activeThumbColor = widget.activeThumbColor ?? theme.activeThumbColor ?? colorScheme.accentPrimary;
    final activeThumbBorderColor =
        widget.activeThumbBorderColor ?? theme.activeThumbBorderColor ?? colorScheme.borderOnAccent;
    final idleThumbColor = widget.idleThumbColor ?? theme.idleThumbColor ?? colorScheme.backgroundOnAccent;
    final idleThumbBorderColor =
        widget.idleThumbBorderColor ?? theme.idleThumbBorderColor ?? colorScheme.borderOpacityStrong;

    final thumbColor = widget.isActive ? activeThumbColor : idleThumbColor;
    final thumbBorderColor = widget.isActive ? activeThumbBorderColor : idleThumbBorderColor;

    return HorizontalSlider(
      onChangeStart: widget.onChangeStart,
      onChanged: widget.onChanged,
      onChangeEnd: widget.onChangeEnd,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            StreamAudioWaveform(
              waveform: widget.waveform,
              limit: widget.limit,
              color: widget.color,
              progress: widget.progress,
              progressColor: widget.progressColor,
              minBarHeight: widget.minBarHeight,
              spacingRatio: widget.spacingRatio,
              heightScale: widget.heightScale,
              inverse: widget.inverse,
            ),
            Builder(
              // Just using it for the calculation of the thumb position.
              builder: (context) {
                final progressWidth = constraints.maxWidth * widget.progress;
                return AnimatedPositionedDirectional(
                  curve: const ElasticOutCurve(1.05),
                  duration: const Duration(milliseconds: 300),
                  start: progressWidth - _kAudioWaveformSliderThumbWidth / 2,
                  child: StreamAudioWaveformSliderThumb(
                    color: thumbColor,
                    borderColor: thumbBorderColor,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// {@template streamAudioWaveformSliderThumb}
/// A widget that represents the thumb of the [StreamAudioWaveformSlider].
/// {@endtemplate}
class StreamAudioWaveformSliderThumb extends StatelessWidget {
  /// {@macro streamAudioWaveformSliderThumb}
  const StreamAudioWaveformSliderThumb({
    super.key,
    this.size = _kAudioWaveformSliderThumbWidth,
    this.color = Colors.white,
    this.borderColor = const Color(0xffecebeb),
    this.elevation = 2,
  });

  /// The width of the thumb.
  final double size;

  /// The color of the thumb.
  final Color color;

  /// The border color of the thumb.
  final Color borderColor;

  /// The elevation of the thumb shadow.
  ///
  /// Defaults to 2.
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;

    return PhysicalModel(
      color: color,
      shape: .circle,
      elevation: elevation,
      shadowColor: colorScheme.shadowColor,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: .all(color: borderColor),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// {@template streamAudioWaveform}
/// A widget that displays an audio waveform.
///
/// The waveform is drawn using the [waveform] data. The waveform is drawn
/// horizontally and the bars grow from right to left.
/// {@endtemplate}
class StreamAudioWaveform extends StatelessWidget {
  /// {@macro streamAudioWaveform}
  const StreamAudioWaveform({
    super.key,
    required this.waveform,
    this.limit = 100,
    this.color,
    this.progress = 0,
    this.progressColor,
    this.minBarHeight,
    this.spacingRatio,
    this.heightScale,
    this.inverse = true,
  });

  /// The waveform data to be drawn.
  ///
  /// Note: The values should be between 0 and 1.
  final List<double> waveform;

  /// The color of the wave bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.color].
  final Color? color;

  /// The number of wave bars that will be drawn on the screen. When the length
  /// of [waveform] is bigger than [limit] only the last [limit] bars will be
  /// shown.
  ///
  /// Defaults to 100.
  final int limit;

  /// The progress of the audio track. Used to show the progress of the audio.
  ///
  /// Defaults to 0.
  final double progress;

  /// The color of the progressed wave bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.progressColor].
  final Color? progressColor;

  /// The minimum height of the bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.minBarHeight].
  final double? minBarHeight;

  /// The ratio of the spacing between the bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.spacingRatio].
  final double? spacingRatio;

  /// The scale of the height of the bars.
  ///
  /// Defaults to [StreamAudioWaveformThemeData.heightScale].
  final double? heightScale;

  /// If true, the bars grow from right to left otherwise they grow from left
  /// to right.
  ///
  /// Defaults to true.
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final theme = StreamAudioWaveformTheme.of(context);
    final colorScheme = context.streamColorScheme;

    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    final color = this.color ?? theme.color ?? colorScheme.borderOpacityStrong;
    final progressColor = this.progressColor ?? theme.progressColor ?? colorScheme.accentPrimary;
    final minBarHeight = this.minBarHeight ?? theme.minBarHeight ?? 2.0;
    final spacingRatio = this.spacingRatio ?? theme.spacingRatio ?? 0.5;
    final heightScale = this.heightScale ?? theme.heightScale ?? 1.0;

    return Transform.flip(
      flipX: isRtl,
      child: CustomPaint(
        willChange: true,
        painter: _WaveformPainter(
          waveform: waveform.reversed,
          limit: limit,
          color: color,
          progress: progress,
          progressColor: progressColor,
          minBarHeight: minBarHeight,
          spacingRatio: spacingRatio,
          heightScale: heightScale,
          inverse: inverse,
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required Iterable<double> waveform,
    this.limit = 100,
    this.color = const Color(0xff7E828B),
    this.progress = 0,
    this.progressColor = const Color(0xff005FFF),
    this.minBarHeight = 2,
    double spacingRatio = 0.5,
    this.heightScale = 1,
    this.inverse = true,
  }) : waveform = [
         ...waveform.take(limit),
         if (waveform.length < limit)
           // Fill the remaining bars with 0 value
           ...List.filled(limit - waveform.length, 0),
       ],
       spacingRatio = spacingRatio.clamp(0, 1);

  final List<double> waveform;
  final Color color;
  final int limit;
  final double progress;
  final Color progressColor;
  final double minBarHeight;
  final double spacingRatio;
  final bool inverse;
  final double heightScale;

  @override
  void paint(Canvas canvas, Size size) {
    final canvasWidth = size.width;
    final canvasHeight = size.height;

    // The total spacing between the bars in the canvas.
    final spacingWidth = canvasWidth * spacingRatio;
    final barsWidth = canvasWidth - spacingWidth;
    final barWidth = barsWidth / limit;
    final barSpacing = spacingWidth / (limit - 1);
    final progressWidth = progress * canvasWidth;

    void paintBar(int index, double barValue) {
      var dx = index * (barWidth + barSpacing) + barWidth / 2;
      if (inverse) dx = canvasWidth - dx;
      final dy = canvasHeight / 2;

      final barHeight = math.max(barValue * canvasHeight * heightScale, minBarHeight);

      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(dx, dy),
          width: barWidth,
          height: barHeight,
        ),
        Radius.circular(barWidth / 2),
      );

      final waveColor = switch (dx <= progressWidth) {
        true => progressColor,
        false => color,
      };

      canvas.drawRRect(rect, Paint()..color = waveColor);
    }

    // Paint all the bars
    waveform.forEachIndexed(paintBar);
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      !const ListEquality<double>().equals(waveform, oldDelegate.waveform) ||
      color != oldDelegate.color ||
      limit != oldDelegate.limit ||
      progress != oldDelegate.progress ||
      progressColor != oldDelegate.progressColor ||
      minBarHeight != oldDelegate.minBarHeight ||
      spacingRatio != oldDelegate.spacingRatio ||
      heightScale != oldDelegate.heightScale ||
      inverse != oldDelegate.inverse;
}

/// {@template horizontalSlider}
/// A widget that allows interactive horizontal sliding gestures.
///
/// The `HorizontalSlider` widget wraps a child widget and allows users to
/// perform sliding gestures horizontally. It can be configured with callbacks
/// to notify the parent widget about the changes in the horizontal value.
/// {@endtemplate}
class HorizontalSlider extends StatefulWidget {
  /// Creates a horizontal slider.
  const HorizontalSlider({
    super.key,
    required this.child,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
  });

  /// The child widget wrapped by the slider.
  final Widget child;

  /// Called when the horizontal value starts changing.
  final ValueChanged<double>? onChangeStart;

  /// Called when the horizontal value changes.
  final ValueChanged<double>? onChanged;

  /// Called when the horizontal value stops changing.
  final ValueChanged<double>? onChangeEnd;

  @override
  State<HorizontalSlider> createState() => _HorizontalSliderState();
}

class _HorizontalSliderState extends State<HorizontalSlider> {
  var _active = false;

  /// Returns true if the slider is interactive.
  bool get isInteractive => widget.onChanged != null;

  /// Converts the visual position to a value based on the text direction.
  double _getValueFromVisualPosition(double visualPosition) {
    final textDirection = Directionality.of(context);
    final value = switch (textDirection) {
      TextDirection.rtl => 1.0 - visualPosition,
      TextDirection.ltr => visualPosition,
    };

    return clampDouble(value, 0, 1);
  }

  /// Converts the local position to a horizontal value.
  double _getValueFromLocalPosition(Offset globalPosition) {
    final box = context.findRenderObject()! as RenderBox;
    final localPosition = box.globalToLocal(globalPosition);
    final visualPosition = localPosition.dx / box.size.width;
    return _getValueFromVisualPosition(visualPosition);
  }

  void _handleDragStart(DragStartDetails details) {
    if (!_active && isInteractive) {
      _active = true;
      final value = _getValueFromLocalPosition(details.globalPosition);
      widget.onChangeStart?.call(value);
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    _handleHorizontalDrag(details.globalPosition);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!mounted) return;

    if (_active && mounted) {
      final value = _getValueFromLocalPosition(details.globalPosition);
      widget.onChangeEnd?.call(value);
      _active = false;
    }
  }

  /// Handles the sliding gesture.
  void _handleHorizontalDrag(Offset globalPosition) {
    if (!mounted) return;

    if (isInteractive) {
      final value = _getValueFromLocalPosition(globalPosition);
      widget.onChanged?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: _handleDragStart,
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: widget.child,
    );
  }
}
