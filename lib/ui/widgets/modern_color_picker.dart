import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/kino_theme.dart';

/// Modern 2D Saturation/Value canvas + Hue spectrum bar + Hex input color picker.
class ModernColorPicker extends StatefulWidget {
  const ModernColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
  });

  final Color color;
  final ValueChanged<Color> onChanged;

  @override
  State<ModernColorPicker> createState() => _ModernColorPickerState();
}

class _ModernColorPickerState extends State<ModernColorPicker> {
  late HSVColor _hsv;
  late final TextEditingController _hexCtrl;
  bool _editingHex = false;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.color);
    _hexCtrl = TextEditingController(text: _formatHex(widget.color));
  }

  @override
  void didUpdateWidget(ModernColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color.toARGB32() != oldWidget.color.toARGB32()) {
      final incoming = HSVColor.fromColor(widget.color);
      // Preserve current hue when saturation or value drops to 0 (greyscale/black).
      _hsv = incoming.saturation == 0 || incoming.value == 0
          ? incoming.withHue(_hsv.hue)
          : incoming;
      if (!_editingHex) {
        _hexCtrl.text = _formatHex(widget.color);
      }
    }
  }

  @override
  void dispose() {
    _hexCtrl.dispose();
    super.dispose();
  }

  static String _formatHex(Color c) {
    return '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  void _emit(HSVColor next) {
    setState(() {
      _hsv = next;
      final c = next.toColor();
      if (!_editingHex) _hexCtrl.text = _formatHex(c);
    });
    widget.onChanged(next.toColor());
  }

  void _handleHexChanged(String raw) {
    final cleaned = raw.trim().replaceAll('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) {
        final color = Color(0xFF000000 | parsed);
        setState(() => _hsv = HSVColor.fromColor(color));
        widget.onChanged(color);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final currentColor = _hsv.toColor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2D Saturation / Value field
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const height = 148.0;

            void updateSv(Offset local) {
              final s = (local.dx / width).clamp(0.0, 1.0);
              final v = (1.0 - local.dy / height).clamp(0.0, 1.0);
              _emit(_hsv.withSaturation(s).withValue(v));
            }

            return GestureDetector(
              onPanDown: (d) => updateSv(d.localPosition),
              onPanUpdate: (d) => updateSv(d.localPosition),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _SvFieldPainter(hue: _hsv.hue),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: t.hairlineStrong),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: (_hsv.saturation * width - 7).clamp(0, width - 14),
                        top: ((1.0 - _hsv.value) * height - 7)
                            .clamp(0, height - 14),
                        child: IgnorePointer(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: currentColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x70000000),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // Horizontal Hue spectrum slider
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const height = 14.0;

            void updateHue(Offset local) {
              final h = ((local.dx / width).clamp(0.0, 1.0) * 360.0) % 360.0;
              _emit(_hsv.withHue(h));
            }

            return GestureDetector(
              onPanDown: (d) => updateHue(d.localPosition),
              onPanUpdate: (d) => updateHue(d.localPosition),
              child: SizedBox(
                width: width,
                height: 20,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: height,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.hairline),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFF0000),
                            Color(0xFFFFFF00),
                            Color(0xFF00FF00),
                            Color(0xFF00FFFF),
                            Color(0xFF0000FF),
                            Color(0xFFFF00FF),
                            Color(0xFFFF0000),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: ((_hsv.hue / 360.0) * width - 8)
                          .clamp(0, width - 16),
                      child: IgnorePointer(
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: HSVColor.fromAHSV(1, _hsv.hue, 1, 1)
                                .toColor(),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x70000000),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // Live preview swatch + Hex input + Copy button
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: currentColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: t.hairlineStrong),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Focus(
                onFocusChange: (focused) {
                  _editingHex = focused;
                  if (!focused) _hexCtrl.text = _formatHex(currentColor);
                },
                child: TextField(
                  controller: _hexCtrl,
                  style: const TextStyle(
                    fontFamily: kMonoFont,
                    fontSize: 12.5,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[#0-9a-fA-F]')),
                    LengthLimitingTextInputFormatter(7),
                  ],
                  onChanged: _handleHexChanged,
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: () => Clipboard.setData(
                ClipboardData(text: _formatHex(currentColor)),
              ),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: t.subtleBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.hairline),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.copy_outlined, size: 14, color: t.textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SvFieldPainter extends CustomPainter {
  _SvFieldPainter({required this.hue});

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hueColor = HSVColor.fromAHSV(1, hue, 1, 1).toColor();

    // Base white -> pure hue horizontally (saturation)
    final satPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.white, hueColor],
      ).createShader(rect);
    canvas.drawRect(rect, satPaint);

    // Overlay transparent -> black vertically (value)
    final valPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black],
      ).createShader(rect);
    canvas.drawRect(rect, valPaint);
  }

  @override
  bool shouldRepaint(_SvFieldPainter oldDelegate) => oldDelegate.hue != hue;
}
