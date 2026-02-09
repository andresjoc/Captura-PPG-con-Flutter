import 'dart:math' as math;

class PpgButterworthBandpass {
  PpgButterworthBandpass({
    this.order = 5,
    this.lowHz = 0.5,
    this.highHz = 3.0,
    required this.sampleRateHz,
  }) : assert(order > 0) {
    final coeffs = _designDigitalBandpassButterworth(
      order: order,
      lowHz: lowHz,
      highHz: highHz,
      sampleRateHz: sampleRateHz,
    );
    _b = coeffs.$1;
    _a = coeffs.$2;
  }

  final int order;
  final double lowHz;
  final double highHz;
  final double sampleRateHz;

  late final List<double> _b;
  late final List<double> _a;

  List<double> filtfilt(List<double> x) {
    if (x.length < 4) return List<double>.from(x);

    final pad = 3 * (math.max(_a.length, _b.length) - 1);
    if (x.length <= pad + 1) {
      return _lfilter(_b, _a, x);
    }

    final left = <double>[];
    for (var i = pad; i >= 1; i--) {
      left.add(2 * x.first - x[i]);
    }

    final right = <double>[];
    for (var i = x.length - 2; i >= x.length - 1 - pad; i--) {
      right.add(2 * x.last - x[i]);
    }

    final padded = <double>[...left, ...x, ...right];

    final forward = _lfilter(_b, _a, padded);
    final reversedForward = forward.reversed.toList();
    final backward = _lfilter(_b, _a, reversedForward).reversed.toList();

    return backward.sublist(pad, pad + x.length);
  }
}

List<double> _lfilter(List<double> b, List<double> a, List<double> x) {
  final y = List<double>.filled(x.length, 0.0);

  for (var n = 0; n < x.length; n++) {
    var acc = 0.0;

    for (var i = 0; i < b.length; i++) {
      if (n - i >= 0) acc += b[i] * x[n - i];
    }

    for (var i = 1; i < a.length; i++) {
      if (n - i >= 0) acc -= a[i] * y[n - i];
    }

    y[n] = acc;
  }

  return y;
}

(List<double>, List<double>) _designDigitalBandpassButterworth({
  required int order,
  required double lowHz,
  required double highHz,
  required double sampleRateHz,
}) {
  final fs2 = 2.0 * sampleRateHz;
  final w1 = fs2 * math.tan(math.pi * lowHz / sampleRateHz);
  final w2 = fs2 * math.tan(math.pi * highHz / sampleRateHz);
  final bw = w2 - w1;
  final w0 = math.sqrt(w1 * w2);

  final analogPoles = <_Complex>[];
  for (var k = 0; k < order; k++) {
    final theta = math.pi * (2 * k + 1 + order) / (2 * order);
    final p = _Complex(math.cos(theta), math.sin(theta));

    final bp = p.scale(bw);
    final disc = bp.mul(bp).sub(_Complex(4 * w0 * w0, 0)).sqrt();
    analogPoles.add(bp.add(disc).scale(0.5));
    analogPoles.add(bp.sub(disc).scale(0.5));
  }

  final zPoles = analogPoles.map((p) {
    final num = _Complex(fs2, 0).add(p);
    final den = _Complex(fs2, 0).sub(p);
    return num.div(den);
  }).toList();

  final zZeros = <_Complex>[
    ...List<_Complex>.filled(order, const _Complex(1, 0)),
    ...List<_Complex>.filled(order, const _Complex(-1, 0)),
  ];

  var b = _polyFromRoots(zZeros);
  var a = _polyFromRoots(zPoles);

  final a0 = a.first;
  b = b.map((e) => e / a0).toList();
  a = a.map((e) => e / a0).toList();

  final fCenter = math.sqrt(lowHz * highHz);
  final omega = 2 * math.pi * fCenter / sampleRateHz;
  final z = _Complex(math.cos(omega), math.sin(omega));
  final num = _evalPolyAtZInv(b, z);
  final den = _evalPolyAtZInv(a, z);
  final gain = den.abs() / (num.abs() == 0 ? 1 : num.abs());

  b = b.map((e) => e * gain).toList();

  return (b, a);
}

List<double> _polyFromRoots(List<_Complex> roots) {
  var coeffs = <_Complex>[const _Complex(1, 0)];

  for (final r in roots) {
    final next = List<_Complex>.filled(
      coeffs.length + 1,
      const _Complex(0, 0),
    );

    for (var i = 0; i < coeffs.length; i++) {
      next[i] = next[i].add(coeffs[i]);
      next[i + 1] = next[i + 1].sub(coeffs[i].mul(r));
    }

    coeffs = next;
  }

  return coeffs.map((c) => c.re).toList();
}

_Complex _evalPolyAtZInv(List<double> coeffs, _Complex z) {
  var acc = const _Complex(0, 0);
  final zInv = _Complex(1, 0).div(z);
  var p = const _Complex(1, 0);

  for (final c in coeffs) {
    acc = acc.add(p.scale(c));
    p = p.mul(zInv);
  }
  return acc;
}

class _Complex {
  const _Complex(this.re, this.im);

  final double re;
  final double im;

  _Complex add(_Complex o) => _Complex(re + o.re, im + o.im);
  _Complex sub(_Complex o) => _Complex(re - o.re, im - o.im);
  _Complex mul(_Complex o) =>
      _Complex(re * o.re - im * o.im, re * o.im + im * o.re);
  _Complex div(_Complex o) {
    final d = o.re * o.re + o.im * o.im;
    return _Complex((re * o.re + im * o.im) / d, (im * o.re - re * o.im) / d);
  }

  _Complex scale(double s) => _Complex(re * s, im * s);

  double abs() => math.sqrt(re * re + im * im);

  _Complex sqrt() {
    final r = abs();
    final t = math.atan2(im, re) / 2;
    return _Complex(math.sqrt(r) * math.cos(t), math.sqrt(r) * math.sin(t));
  }
}
