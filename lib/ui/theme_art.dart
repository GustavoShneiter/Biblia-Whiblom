import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_theme.dart';

/// Individual artwork regions from the user's approved references.
/// Only the illustration/photo region is painted; UI/text is built in Flutter.
class ThemeArt extends StatefulWidget {
  static Future<void> preload(String key) async {
    await _ThemeArtState._image(key);
  }

  final String? themeKey;
  final String subject;
  const ThemeArt({super.key, this.themeKey, this.subject = 'hero'});
  @override
  State<ThemeArt> createState() => _ThemeArtState();
}

class _ThemeArtState extends State<ThemeArt> {
  static final Map<String, Future<ui.Image>> _cache = {};
  static Future<ui.Image> _image(String key) =>
      _cache.putIfAbsent(key, () async {
        final bytes = await rootBundle.load('assets/themes/$key.png');
        final codec =
            await ui.instantiateImageCodec(bytes.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        codec.dispose();
        return frame.image;
      });
  @override
  Widget build(BuildContext context) {
    final key = widget.themeKey ?? AppTheme.keyOf(context);
    return ExcludeSemantics(
        child: FutureBuilder<ui.Image>(
            future: _image(key),
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return const SizedBox(width: 120, height: 100);
              return CustomPaint(
                  painter: _Crop(snapshot.data!, key, widget.subject),
                  size: const Size(220, 180));
            }));
  }
}

class _Crop extends CustomPainter {
  final ui.Image image;
  final String themeKey, subject;
  _Crop(this.image, this.themeKey, this.subject);
  @override
  void paint(Canvas canvas, Size size) {
    final photographic = [
      AppTheme.classic,
      AppTheme.editorial,
      AppTheme.reading
    ].contains(themeKey);
    Rect region;
    if (photographic) {
      if (subject == 'hero') {
        region = themeKey == AppTheme.classic
            ? const Rect.fromLTWH(49, 295, 902, 455)
            : themeKey == AppTheme.reading
                ? const Rect.fromLTWH(645, 450, 305, 375)
                : const Rect.fromLTWH(539, 985, 390, 285);
      } else {
        region = themeKey == AppTheme.classic
            ? Rect.fromLTWH(49, subject == 'study' ? 1401 : 1210, 184, 138)
            : themeKey == AppTheme.editorial
                ? Rect.fromLTWH(subject == 'study' ? 539 : 69, 985, 390, 285)
                : const Rect.fromLTWH(646, 450, 305, 375);
      }
    } else if (subject == 'hero') {
      region = themeKey == AppTheme.garden
          ? const Rect.fromLTWH(527, 402, 374, 351)
          : themeKey == AppTheme.adventure
              ? const Rect.fromLTWH(527, 413, 369, 344)
              : const Rect.fromLTWH(558, 403, 359, 353);
    } else {
      region = Rect.fromLTWH(subject == 'study' ? 539 : 71, 989, 390, 218);
    }
    region = Rect.fromLTWH(
        region.left * image.width / 1000,
        region.top * image.height / 2080,
        region.width * image.width / 1000,
        region.height * image.height / 2080);
    final fitted = applyBoxFit(
        photographic ? BoxFit.cover : BoxFit.contain, region.size, size);
    final dest =
        Alignment.center.inscribe(fitted.destination, Offset.zero & size);
    final source = Alignment.center.inscribe(fitted.source, region);
    canvas.save();
    if (!photographic && subject == 'hero') {
      final cut = Rect.fromLTRB(
          dest.left +
              (824 * image.width / 1000 - source.left) /
                  source.width *
                  dest.width,
          dest.top +
              (710 * image.height / 2080 - source.top) /
                  source.height *
                  dest.height,
          dest.right,
          dest.bottom);
      canvas.clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(dest)
        ..addRect(cut));
    }
    canvas.drawImageRect(
        image, source, dest, Paint()..filterQuality = FilterQuality.high);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Crop old) =>
      image != old.image || themeKey != old.themeKey || subject != old.subject;
}

class ThemeEmpty extends StatelessWidget {
  final String text;
  const ThemeEmpty(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(
                width: 170, height: 120, child: ThemeArt(subject: 'study')),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
          ])));
}
