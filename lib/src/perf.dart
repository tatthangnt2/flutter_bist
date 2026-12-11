part of '../flutter_bist.dart';

/// Summary of the frames measured between `perf('start')` and `perf('stop')` (from [ui.FrameTiming], works in release)
class BistFrameStats {
  /// Frames measured
  final int count;

  /// Build (UI thread) and raster times in ms: median, 90th, 99th percentile, worst
  final double buildP50, buildP90, buildP99, rasterP50, rasterP90, rasterP99, worst;

  /// Frames whose build or raster time is over [budgetMs]
  final int slow;

  /// Frame budget in ms (16 for 60 Hz)
  final double budgetMs;

  const BistFrameStats({
    required this.count,
    required this.buildP50,
    required this.buildP90,
    required this.buildP99,
    required this.rasterP50,
    required this.rasterP90,
    required this.rasterP99,
    required this.worst,
    required this.slow,
    required this.budgetMs,
  });

  factory BistFrameStats.of(List<ui.FrameTiming> frames, {double budgetMs = 16}) {
    double ms(Duration d) => d.inMicroseconds / 1000;
    final build = [for (final f in frames) ms(f.buildDuration)]..sort();
    final raster = [for (final f in frames) ms(f.rasterDuration)]..sort();
    double pct(List<double> v, double p) => v.isEmpty ? 0 : v[math.min(v.length - 1, (p * v.length).ceil() - 1).clamp(0, v.length - 1)];
    var slow = 0;
    var worst = 0.0;
    for (var i = 0; i < frames.length; i++) {
      final b = ms(frames[i].buildDuration), r = ms(frames[i].rasterDuration);
      if (b > budgetMs || r > budgetMs) slow++;
      worst = math.max(worst, math.max(b, r));
    }
    return BistFrameStats(
      count: frames.length,
      buildP50: pct(build, .5),
      buildP90: pct(build, .9),
      buildP99: pct(build, .99),
      rasterP50: pct(raster, .5),
      rasterP90: pct(raster, .9),
      rasterP99: pct(raster, .99),
      worst: worst,
      slow: slow,
      budgetMs: budgetMs,
    );
  }

  /// Share of slow frames, 0–100
  double get slowPercent => count == 0 ? 0 : slow * 100 / count;

  static String _f(double v) => v.toStringAsFixed(1);

  /// One line for the step log / `BIST|` line, e.g. `120 frames, slow 3 (2.5%), build p50/p90/p99 4.1/7.9/15.2 ms, …`
  String describe() =>
      '$count frames, slow $slow (${_f(slowPercent)}%), build p50/p90/p99 ${_f(buildP50)}/${_f(buildP90)}/${_f(buildP99)} ms, '
      'raster ${_f(rasterP50)}/${_f(rasterP90)}/${_f(rasterP99)} ms, worst ${_f(worst)} ms';

  Map<String, Object> toJson() => {
    'frames': count,
    'slow': slow,
    'slowPercent': double.parse(_f(slowPercent)),
    'buildP50': buildP50,
    'buildP90': buildP90,
    'buildP99': buildP99,
    'rasterP50': rasterP50,
    'rasterP90': rasterP90,
    'rasterP99': rasterP99,
    'worst': worst,
    'budgetMs': budgetMs,
  };
}
