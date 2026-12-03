// Pure-Dart brand identity PNG asset generator for NutroFactor.
// Uses ONLY dart:io, dart:math, and dart:typed_data (zero pub dependencies)
// so local builds and CI workflows can regenerate raster assets deterministically.
//
// Usage:
//   dart tool/generate_brand_assets.dart

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  final stopwatch = Stopwatch()..start();

  final specs = <_AssetSpec>[
    const _AssetSpec(
      path: 'assets/icon/app_icon.png',
      size: 1024,
      emblemScale: 1.0,
      includeBackground: true,
    ),
    const _AssetSpec(
      path: 'assets/icon/app_icon_foreground.png',
      size: 1024,
      emblemScale: 0.66, // Android 12+ adaptive icon safe zone (66%)
      includeBackground: false,
    ),
    const _AssetSpec(
      path: 'assets/icon/splash_logo.png',
      size: 512,
      emblemScale: 0.72, // Centered emblem padded cleanly for Android 12+ splash mask
      includeBackground: false,
    ),
  ];

  final renderer = _NutroFactorRenderer();
  final encoder = _PngEncoder();

  for (final spec in specs) {
    final rgba = renderer.render(
      size: spec.size,
      emblemScale: spec.emblemScale,
      includeBackground: spec.includeBackground,
    );
    final pngBytes = encoder.encodeRgba(
      width: spec.size,
      height: spec.size,
      rgba: rgba,
    );

    final file = File(spec.path);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(pngBytes, flush: true);

    stdout.writeln(
      'Generated ${spec.path} (${spec.size}x${spec.size}, ${pngBytes.length} bytes)',
    );
  }

  stopwatch.stop();
  stdout.writeln(
    'Brand asset generation completed in ${stopwatch.elapsedMilliseconds} ms.',
  );
}

class _AssetSpec {
  const _AssetSpec({
    required this.path,
    required this.size,
    required this.emblemScale,
    required this.includeBackground,
  });

  final String path;
  final int size;
  final double emblemScale;
  final bool includeBackground;
}

class _ColorRgb {
  const _ColorRgb(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

class _ArcGeometry {
  _ArcGeometry({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.strokeWidth,
    required double startDeg,
    required double sweepDeg,
    required this.color,
  })  : halfStroke = strokeWidth * 0.5,
        halfSweep = (sweepDeg * math.pi / 180.0) * 0.5,
        midAngle = ((startDeg + sweepDeg * 0.5) * math.pi / 180.0),
        startX = cx + radius * math.cos(startDeg * math.pi / 180.0),
        startY = cy + radius * math.sin(startDeg * math.pi / 180.0),
        endX = cx + radius * math.cos((startDeg + sweepDeg) * math.pi / 180.0),
        endY = cy + radius * math.sin((startDeg + sweepDeg) * math.pi / 180.0);

  final double cx;
  final double cy;
  final double radius;
  final double strokeWidth;
  final double halfStroke;
  final double halfSweep;
  final double midAngle;
  final double startX;
  final double startY;
  final double endX;
  final double endY;
  final _ColorRgb color;

  /// Exact Euclidean signed distance to a circular arc with rounded caps.
  double sdf(double x, double y) {
    final dx = x - cx;
    final dy = y - cy;
    final theta = math.atan2(dy, dx);

    var diff = theta - midAngle;
    while (diff > math.pi) {
      diff -= 2.0 * math.pi;
    }
    while (diff < -math.pi) {
      diff += 2.0 * math.pi;
    }

    final double centerDist;
    if (diff.abs() <= halfSweep) {
      final r = math.sqrt(dx * dx + dy * dy);
      centerDist = (r - radius).abs();
    } else {
      final d1x = x - startX;
      final d1y = y - startY;
      final d2x = x - endX;
      final d2y = y - endY;
      final d1Sq = d1x * d1x + d1y * d1y;
      final d2Sq = d2x * d2x + d2y * d2y;
      centerDist = math.sqrt(d1Sq < d2Sq ? d1Sq : d2Sq);
    }
    return centerDist - halfStroke;
  }
}

class _Polygon2D {
  const _Polygon2D(this.xs, this.ys);

  final List<double> xs;
  final List<double> ys;

  /// Exact Euclidean signed distance to a simple closed polygon.
  double sdf(double x, double y) {
    final n = xs.length;
    var minDistSq = double.infinity;
    var inside = false;

    for (var i = 0, j = n - 1; i < n; j = i++) {
      final xi = xs[i];
      final yi = ys[i];
      final xj = xs[j];
      final yj = ys[j];

      final distSq = _pointToSegmentDistSq(x, y, xj, yj, xi, yi);
      if (distSq < minDistSq) {
        minDistSq = distSq;
      }

      final intersects =
          ((yi > y) != (yj > y)) &&
          (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
      if (intersects) {
        inside = !inside;
      }
    }

    final dist = math.sqrt(minDistSq);
    return inside ? -dist : dist;
  }
}

double _pointToSegmentDistSq(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final abx = bx - ax;
  final aby = by - ay;
  final apx = px - ax;
  final apy = py - ay;
  final abLenSq = abx * abx + aby * aby;
  if (abLenSq <= 0.0) {
    return apx * apx + apy * apy;
  }
  var t = (apx * abx + apy * aby) / abLenSq;
  if (t < 0.0) {
    t = 0.0;
  } else if (t > 1.0) {
    t = 1.0;
  }
  final cx = ax + abx * t;
  final cy = ay + aby * t;
  final dx = px - cx;
  final dy = py - cy;
  return dx * dx + dy * dy;
}

double _sdfRect(
  double x,
  double y,
  double minX,
  double minY,
  double maxX,
  double maxY,
) {
  final cx = (minX + maxX) * 0.5;
  final cy = (minY + maxY) * 0.5;
  final hx = (maxX - minX) * 0.5;
  final hy = (maxY - minY) * 0.5;
  final dx = (x - cx).abs() - hx;
  final dy = (y - cy).abs() - hy;
  final ox = dx > 0.0 ? dx : 0.0;
  final oy = dy > 0.0 ? dy : 0.0;
  final outside = math.sqrt(ox * ox + oy * oy);
  final inside = math.min(math.max(dx, dy), 0.0);
  return outside + inside;
}

class _NutroFactorRenderer {
  _NutroFactorRenderer()
      : _arcs = <_ArcGeometry>[
          // Outer Arc (Calories / Protein): Pure Alabaster #FAFAFA, 290 deg sweep
          _ArcGeometry(
            cx: _center,
            cy: _center,
            radius: 400.0,
            strokeWidth: 44.0,
            startDeg: -90.0,
            sweepDeg: 290.0,
            color: _alabaster,
          ),
          // Middle Arc (Carbs): Metallic Silver #A1A1AA, 240 deg sweep
          _ArcGeometry(
            cx: _center,
            cy: _center,
            radius: 328.0,
            strokeWidth: 34.0,
            startDeg: 165.0,
            sweepDeg: 240.0,
            color: _silver,
          ),
          // Inner Arc (Fat / Metabolic): Graphite #52525B, 195 deg sweep
          _ArcGeometry(
            cx: _center,
            cy: _center,
            radius: 268.0,
            strokeWidth: 26.0,
            startDeg: 35.0,
            sweepDeg: 195.0,
            color: _graphite,
          ),
        ];

  static const double _canonicalSize = 1024.0;
  static const double _center = 512.0;
  static const double _glowRadius = 480.0;

  static const _ColorRgb _alabaster = _ColorRgb(250.0, 250.0, 250.0); // #FAFAFA
  static const _ColorRgb _silver = _ColorRgb(161.0, 161.0, 170.0); // #A1A1AA
  static const _ColorRgb _graphite = _ColorRgb(82.0, 82.0, 91.0); // #52525B

  // Center monogram orthogonal-cut diagonal quads and fulcrum diamond matching SVG master.
  static const _Polygon2D _upperDiagonal = _Polygon2D(
    <double>[388.0, 438.0, 504.87, 472.18],
    <double>[376.0, 376.0, 467.87, 491.64],
  );

  static const _Polygon2D _lowerDiagonal = _Polygon2D(
    <double>[551.82, 636.0, 586.0, 519.13],
    <double>[532.36, 648.0, 648.0, 556.13],
  );

  static const _Polygon2D _fulcrumDiamond = _Polygon2D(
    <double>[512.0, 556.0, 512.0, 468.0],
    <double>[480.0, 512.0, 544.0, 512.0],
  );

  static const List<double> _subOffsets = <double>[
    -0.375,
    -0.125,
    0.125,
    0.375,
  ];

  final List<_ArcGeometry> _arcs;

  /// Exact SDF union for the geometric "N" monogram fused with its metabolic fulcrum.
  double _monogramSdf(double x, double y) {
    // Fast bounding box reject (all monogram primitives lie within [388..636] x [376..648])
    if (x < 360.0 || x > 664.0 || y < 348.0 || y > 676.0) {
      final dx = x < 388.0 ? 388.0 - x : (x > 636.0 ? x - 636.0 : 0.0);
      final dy = y < 376.0 ? 376.0 - y : (y > 648.0 ? y - 648.0 : 0.0);
      return math.sqrt(dx * dx + dy * dy);
    }

    var d = _sdfRect(x, y, 388.0, 376.0, 428.0, 648.0);
    final rightStem = _sdfRect(x, y, 596.0, 376.0, 636.0, 648.0);
    if (rightStem < d) d = rightStem;

    final upperDiag = _upperDiagonal.sdf(x, y);
    if (upperDiag < d) d = upperDiag;

    final lowerDiag = _lowerDiagonal.sdf(x, y);
    if (lowerDiag < d) d = lowerDiag;

    final diamond = _fulcrumDiamond.sdf(x, y);
    if (diamond < d) d = diamond;

    return d;
  }

  /// Evaluates adaptive 4x4 (16-tap) supersampled SDF coverage in [0.0, 1.0].
  double _coverage(
    double cx,
    double cy,
    double canonicalPerPixel,
    double Function(double x, double y) sdfFn,
  ) {
    final centerDist = sdfFn(cx, cy);
    final band = 1.6 * canonicalPerPixel;
    if (centerDist <= -band) {
      return 1.0;
    }
    if (centerDist >= band) {
      return 0.0;
    }

    final subAa = 0.25 * canonicalPerPixel;
    var sum = 0.0;
    for (final oy in _subOffsets) {
      final sy = cy + oy * canonicalPerPixel;
      for (final ox in _subOffsets) {
        final sx = cx + ox * canonicalPerPixel;
        final sd = sdfFn(sx, sy);
        var sample = 0.5 - sd / subAa;
        if (sample < 0.0) {
          sample = 0.0;
        } else if (sample > 1.0) {
          sample = 1.0;
        }
        sum += sample;
      }
    }
    return sum * (1.0 / 16.0);
  }

  Uint8List render({
    required int size,
    required double emblemScale,
    required bool includeBackground,
  }) {
    final pixels = Uint8List(size * size * 4);
    final halfSize = size * 0.5;
    final canonicalPerPixel = _canonicalSize / (size * emblemScale);
    final bgPerPixel = _canonicalSize / size;

    var outIdx = 0;
    for (var py = 0; py < size; py++) {
      final dyPx = py + 0.5 - halfSize;
      final cy = _center + dyPx * canonicalPerPixel;
      final bgY = _center + dyPx * bgPerPixel;

      for (var px = 0; px < size; px++) {
        final dxPx = px + 0.5 - halfSize;
        final cx = _center + dxPx * canonicalPerPixel;

        // Premultiplied accumulator (r, g, b in [0..255], a in [0..1])
        var r = 0.0;
        var g = 0.0;
        var b = 0.0;
        var a = 0.0;

        if (includeBackground) {
          final bgX = _center + dxPx * bgPerPixel;
          final dist = math.sqrt(
            (bgX - _center) * (bgX - _center) +
                (bgY - _center) * (bgY - _center),
          );
          final t = dist / _glowRadius;
          if (t < 1.0) {
            if (t <= 0.55) {
              // #18181B (24,24,27) -> #0C0C0E (12,12,14)
              final u = t / 0.55;
              r = 24.0 + (12.0 - 24.0) * u;
              g = 24.0 + (12.0 - 24.0) * u;
              b = 27.0 + (14.0 - 27.0) * u;
            } else {
              // #0C0C0E (12,12,14) -> #000000 (0,0,0)
              final u = (t - 0.55) / 0.45;
              r = 12.0 * (1.0 - u);
              g = 12.0 * (1.0 - u);
              b = 14.0 * (1.0 - u);
            }
          }
          a = 1.0;
        }

        // Composite concentric orbital macro arcs (back-to-front)
        for (final arc in _arcs) {
          final cov = _coverage(cx, cy, canonicalPerPixel, arc.sdf);
          if (cov > 0.0) {
            final inv = 1.0 - cov;
            r = arc.color.r * cov + r * inv;
            g = arc.color.g * cov + g * inv;
            b = arc.color.b * cov + b * inv;
            a = cov + a * inv;
          }
        }

        // Composite center geometric "N" monogram + metabolic fulcrum
        final monoCov = _coverage(cx, cy, canonicalPerPixel, _monogramSdf);
        if (monoCov > 0.0) {
          final inv = 1.0 - monoCov;
          r = _alabaster.r * monoCov + r * inv;
          g = _alabaster.g * monoCov + g * inv;
          b = _alabaster.b * monoCov + b * inv;
          a = monoCov + a * inv;
        }

        // Unpremultiply to straight RGBA for PNG storage
        if (a <= 0.0) {
          pixels[outIdx++] = 0;
          pixels[outIdx++] = 0;
          pixels[outIdx++] = 0;
          pixels[outIdx++] = 0;
        } else {
          final invA = 1.0 / a;
          pixels[outIdx++] = (r * invA).round().clamp(0, 255);
          pixels[outIdx++] = (g * invA).round().clamp(0, 255);
          pixels[outIdx++] = (b * invA).round().clamp(0, 255);
          pixels[outIdx++] = (a * 255.0).round().clamp(0, 255);
        }
      }
    }

    return pixels;
  }
}

/// Minimal, spec-compliant PNG encoder (8-bit RGBA, zlib deflate, IEEE CRC32).
class _PngEncoder {
  _PngEncoder() : _crcTable = _buildCrcTable();

  static const List<int> _signature = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ];

  final Uint32List _crcTable;

  static Uint32List _buildCrcTable() {
    final table = Uint32List(256);
    for (var n = 0; n < 256; n++) {
      var c = n;
      for (var k = 0; k < 8; k++) {
        if ((c & 1) != 0) {
          c = 0xEDB88320 ^ (c >>> 1);
        } else {
          c = c >>> 1;
        }
      }
      table[n] = c;
    }
    return table;
  }

  int _crc32(List<int> typeBytes, List<int> data) {
    var crc = 0xFFFFFFFF;
    for (final byte in typeBytes) {
      crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >>> 8);
    }
    for (final byte in data) {
      crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  Uint8List encodeRgba({
    required int width,
    required int height,
    required Uint8List rgba,
  }) {
    if (rgba.length != width * height * 4) {
      throw ArgumentError(
        'Expected ${width * height * 4} RGBA bytes, got ${rgba.length}.',
      );
    }

    // Build IHDR payload (13 bytes)
    final ihdr = Uint8List(13);
    final ihdrView = ByteData.sublistView(ihdr);
    ihdrView.setUint32(0, width, Endian.big);
    ihdrView.setUint32(4, height, Endian.big);
    ihdr[8] = 8; // Bit depth: 8 bits per channel
    ihdr[9] = 6; // Color type: 6 (Truecolour with alpha / RGBA)
    ihdr[10] = 0; // Compression method: deflate/inflate
    ihdr[11] = 0; // Filter method: adaptive
    ihdr[12] = 0; // Interlace method: none

    // Prepare scanlines with filter byte 0 (None) per row
    final rowStride = width * 4;
    final scanlines = Uint8List(height * (rowStride + 1));
    for (var y = 0; y < height; y++) {
      final dstStart = y * (rowStride + 1);
      scanlines[dstStart] = 0; // Filter type 0 (None)
      scanlines.setRange(
        dstStart + 1,
        dstStart + 1 + rowStride,
        rgba,
        y * rowStride,
      );
    }

    final compressed = ZLibCodec(level: 9).encode(scanlines);

    final out = BytesBuilder(copy: false)
      ..add(_signature)
      ..add(_buildChunk('IHDR', ihdr))
      ..add(_buildChunk('IDAT', compressed))
      ..add(_buildChunk('IEND', Uint8List(0)));

    return out.toBytes();
  }

  Uint8List _buildChunk(String type, List<int> data) {
    final typeBytes = type.codeUnits;
    final length = data.length;
    final chunk = Uint8List(12 + length);
    final view = ByteData.sublistView(chunk);

    view.setUint32(0, length, Endian.big);
    chunk.setRange(4, 8, typeBytes);
    if (length > 0) {
      chunk.setRange(8, 8 + length, data);
    }
    final crc = _crc32(typeBytes, data);
    view.setUint32(8 + length, crc, Endian.big);
    return chunk;
  }
}
