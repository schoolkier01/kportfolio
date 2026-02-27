import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widget/navbar.dart';

// ── Project Data ──────────────────────────────────────────────────────────────
class _Project {
  final String title, description, tech, link, image;
  final List<Color> planetGradient;
  final Color glowColor;
  final double planetSize;
  final String planetLabel;
  final double orbitRadius;
  final bool hasSaturnRing;
  final bool isFuture;

  const _Project({
    required this.title,
    required this.description,
    required this.tech,
    required this.link,
    required this.image,
    required this.planetGradient,
    required this.glowColor,
    required this.planetSize,
    required this.planetLabel,
    required this.orbitRadius,
    this.hasSaturnRing = false,
    this.isFuture = false,
  });

  Color get primaryColor => planetGradient.first;
}

const _projects = [
  _Project(
    title: 'Zypher',
    description:
        'Built with Ionic Angular Framework. A Website featuring one of the pioneer of Virtual K-POP Idol named, "PLAVE."',
    tech: 'Ionic Angular · PHP · GDrive',
    link: 'https://drive.google.com/file/d/1yGQ3wCEDTHzQ-RSbFyhZdx9vxuaKuBN0/view?usp=sharing',
    image: 'assets/images/z1.png',
    planetGradient: [Color(0xFF80DEEA), Color(0xFF4FC3F7), Color(0xFF0277BD)],
    glowColor: Color(0xFF00B0FF),
    planetSize: 36,
    planetLabel: 'Mercury',
    orbitRadius: 110,
  ),
  _Project(
    title: 'Personal Website',
    description:
        'Personal Website showcasing portfolio which includes tabs like Home, About, Portfolio, Activity, Contact.',
    link: 'https://drive.google.com/file/d/15hTNgbleY5PRAhR7zpZtzHNSopWDZee1/view?usp=sharing',
    tech: 'PHP · HTML · CSS · JavaScript · XAMPP',
    image: 'assets/images/z2.png',
    planetGradient: [Color(0xFFFFE082), Color(0xFFFFB300), Color(0xFFE65100)],
    glowColor: Color(0xFFFF9800),
    planetSize: 44,
    planetLabel: 'Venus',
    orbitRadius: 185,
  ),
  _Project(
    title: 'MediQnect',
    description:
        'A Mobile Application for Medicine Reminder with both Pill and Syrup forms, featuring user-friendly interface, customizable schedules, and timely notifications to ensure medication adherence. It also features a Hardware compartments for better efficency.',
    tech: 'Ionic Angular · PHP · Python · GDrive',
    link: 'https://drive.google.com/file/d/1K-DNUhln9yVSTtpsz9Wi8-bZRHvOWTSS/view?usp=sharing',
    image: 'assets/images/z3.png',
    planetGradient: [Color(0xFFA5D6A7), Color(0xFF43A047), Color(0xFF1B5E20)],
    glowColor: Color(0xFF4CAF50),
    planetSize: 42,
    planetLabel: 'Earth',
    orbitRadius: 265,
  ),
  _Project(
    title: 'Islayin',
    description:
        'The first of its kind, Islayin is a webapp that translates slangs to formal or informal FIlipino, English but with a catch it uses a Multimodal wherein it detects emotion following the INSIDE OUT Film. It also has different transformational tone layer for better tone adjustment via the emotions.',
    tech: 'Flutter · Multimodal · Dart · Python · API\'s · Ai · Fast API',
    link: 'https://drive.google.com/file/d/1uiGj4qOIfnhx-s2hL1ASmhebW8oR7fj7/view?usp=sharing',
    image: 'assets/images/z4.png',
    planetGradient: [Color(0xFFEF9A9A), Color(0xFFE53935), Color(0xFFB71C1C)],
    glowColor: Color(0xFFF44336),
    planetSize: 32,
    planetLabel: 'Mars',
    orbitRadius: 345,
  ),
  _Project(
    title: 'MovieMates',
    description:
        'A Ionic angular websites preview in mobile. It is a movie booking system that features real time purchasing seats just like going in person in cinema.',
    tech: 'Ionic Angular · PHP · GDrive',
    link: 'https://drive.google.com/file/d/1LFvq0VAlIYFxmqsrZ-pd_3rFucHMVBRY/view?usp=sharing',
    image: 'assets/images/z5.png',
    planetGradient: [Color(0xFFCE93D8), Color(0xFFAB47BC), Color(0xFF6A1B9A)],
    glowColor: Color(0xFF9C27B0),
    planetSize: 60,
    planetLabel: 'Jupiter',
    orbitRadius: 430,
  ),
  _Project(
    title: 'HariTreats',
    description:
        'Features a filipino classic tapsilog foods wherein it\'s a bookkeeping system for ordering and adding wishlist items.',
    tech: 'PHP · CSS · JavaScript · XAMPP',
    link: 'https://drive.google.com/file/d/115-5xYuMUqmGT1B5YltoR8xR55l9yl8k/view?usp=sharing',
    image: 'assets/images/z6.png',
    planetGradient: [Color(0xFFFFF176), Color(0xFFFFD600), Color(0xFFE65100)],
    glowColor: Color(0xFFFFEB3B),
    planetSize: 54,
    planetLabel: 'Saturn',
    orbitRadius: 520,
    hasSaturnRing: true,
  ),

  // ── FUTURE PLANETS ──────────────────────────────────────────────────────────
  _Project(
    title: 'Coming Soon',
    description: 'A future project is currently in the works. Stay tuned for something exciting!',
    tech: '???',
    link: '',
    image: '',
    planetGradient: [Color(0xFF80CBC4), Color(0xFF26A69A), Color(0xFF004D40)],
    glowColor: Color(0xFF4DB6AC),
    planetSize: 46,
    planetLabel: 'Uranus',
    orbitRadius: 615,
    isFuture: true,
  ),
  _Project(
    title: 'Coming Soon',
    description: 'Another future project is being planned. Something extraordinary is on the horizon.',
    tech: '???',
    link: '',
    image: '',
    planetGradient: [Color(0xFF5C6BC0), Color(0xFF3949AB), Color(0xFF1A237E)],
    glowColor: Color(0xFF7986CB),
    planetSize: 44,
    planetLabel: 'Neptune',
    orbitRadius: 710,
    isFuture: true,
  ),
];

// ── Explosion Particle ────────────────────────────────────────────────────────
class _Particle {
  Offset position;
  Offset velocity;
  double size;
  Color color;
  double life;

  _Particle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.color,
    required this.life,
  });
}

// ── Explosion Overlay Painter ─────────────────────────────────────────────────
class _ExplosionOverlayPainter extends CustomPainter {
  final List<_Particle> particles;
  final Offset origin;
  _ExplosionOverlayPainter({required this.particles, required this.origin});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final opacity = (p.life * p.life).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.5);
      canvas.drawCircle(origin + p.position, p.size * p.life, paint);
    }
  }

  @override
  bool shouldRepaint(_ExplosionOverlayPainter old) => true;
}

// ── 3D Planet Painter ─────────────────────────────────────────────────────────
class _PlanetPainter extends CustomPainter {
  final List<Color> gradient;
  final Color glowColor;
  final double size;
  final bool isSelected;
  final bool hasBands;
  final bool isFuture;
  final double futurePulse;

  _PlanetPainter({
    required this.gradient,
    required this.glowColor,
    required this.size,
    required this.isSelected,
    this.hasBands = false,
    this.isFuture = false,
    this.futurePulse = 0.0,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(s.width / 2, s.height / 2);
    final r = size / 2;

    if (isFuture) {
      // Full glow — same as normal planets
      canvas.drawCircle(
        center,
        r * 1.4,
        Paint()
          ..color = glowColor.withOpacity(isSelected ? 0.45 : 0.20)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.8),
      );

      // Full brightness sphere
      final spherePaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 0.85,
          colors: [
            gradient[0],
            gradient.length > 1 ? gradient[1] : gradient[0],
            gradient.last,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, spherePaint);

      // Full specular highlight
      canvas.drawCircle(
        Offset(center.dx - r * 0.32, center.dy - r * 0.30),
        r * 0.28,
        Paint()
          ..color = Colors.white.withOpacity(0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.18),
      );
      canvas.drawCircle(
        Offset(center.dx - r * 0.35, center.dy - r * 0.33),
        r * 0.08,
        Paint()..color = Colors.white.withOpacity(0.70),
      );
      canvas.drawCircle(
        Offset(center.dx + r * 0.25, center.dy + r * 0.20),
        r * 0.65,
        Paint()
          ..color = Colors.black.withOpacity(0.22)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.4),
      );
      return;
    }

    // ── Normal planet ──
    canvas.drawCircle(
      center,
      r * 1.4,
      Paint()
        ..color = glowColor.withOpacity(isSelected ? 0.45 : 0.20)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.8),
    );

    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        radius: 0.85,
        colors: [
          gradient[0],
          gradient.length > 1 ? gradient[1] : gradient[0],
          gradient.last,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, spherePaint);

    if (hasBands) {
      final bandColors = [
        const Color(0xFFFFCC80).withOpacity(0.3),
        const Color(0xFFBF360C).withOpacity(0.25),
        const Color(0xFFFFE0B2).withOpacity(0.2),
      ];
      for (int i = 0; i < 3; i++) {
        final bandY = center.dy - r * 0.3 + i * r * 0.3;
        final bandRect = Rect.fromCenter(
            center: Offset(center.dx, bandY), width: r * 2, height: r * 0.2);
        canvas.save();
        canvas.clipRRect(RRect.fromRectAndRadius(
            Rect.fromCircle(center: center, radius: r), Radius.circular(r)));
        canvas.drawRect(bandRect, Paint()..color = bandColors[i]);
        canvas.restore();
      }
    }

    canvas.drawCircle(
      Offset(center.dx - r * 0.32, center.dy - r * 0.30),
      r * 0.28,
      Paint()
        ..color = Colors.white.withOpacity(0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.18),
    );
    canvas.drawCircle(
      Offset(center.dx - r * 0.35, center.dy - r * 0.33),
      r * 0.08,
      Paint()..color = Colors.white.withOpacity(0.70),
    );
    canvas.drawCircle(
      Offset(center.dx + r * 0.25, center.dy + r * 0.20),
      r * 0.65,
      Paint()
        ..color = Colors.black.withOpacity(0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.4),
    );
  }

  @override
  bool shouldRepaint(_PlanetPainter old) =>
      old.isSelected != isSelected ||
      old.size != size ||
      old.futurePulse != futurePulse;
}

// ── Spaceship Painter ─────────────────────────────────────────────────────────
class _ShipPainter extends CustomPainter {
  final double thrustAnim;
  _ShipPainter(this.thrustAnim);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    if (thrustAnim > 0) {
      final flameLen = 10.0 + thrustAnim * 8;
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx - 12 - flameLen / 2, cy),
            width: flameLen,
            height: 5),
        Paint()
          ..shader = LinearGradient(colors: [
            Colors.transparent,
            const Color(0xFFFF9800).withOpacity(0.9),
            const Color(0xFFFFEB3B),
          ]).createShader(
              Rect.fromLTWH(cx - 12 - flameLen, cy - 3, flameLen, 6))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    final bodyPath = Path()
      ..moveTo(cx + 14, cy)
      ..lineTo(cx - 6, cy - 7)
      ..lineTo(cx - 10, cy)
      ..lineTo(cx - 6, cy + 7)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = const Color(0xFFECEFF1));

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + 4, cy), width: 9, height: 6),
      Paint()..color = const Color(0xFF80D8FF).withOpacity(0.9),
    );

    canvas.drawPath(
      Path()
        ..moveTo(cx + 2, cy - 7)
        ..lineTo(cx - 8, cy - 18)
        ..lineTo(cx - 12, cy - 7)
        ..close(),
      Paint()..color = const Color(0xFFB0BEC5),
    );

    canvas.drawPath(
      Path()
        ..moveTo(cx + 2, cy + 7)
        ..lineTo(cx - 8, cy + 18)
        ..lineTo(cx - 12, cy + 7)
        ..close(),
      Paint()..color = const Color(0xFFB0BEC5),
    );

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - 10, cy), width: 6, height: 8),
      Paint()..color = const Color(0xFF546E7A),
    );
  }

  @override
  bool shouldRepaint(_ShipPainter old) => old.thrustAnim != thrustAnim;
}

// ── Screen ────────────────────────────────────────────────────────────────────
class ProjScreen extends StatefulWidget {
  const ProjScreen({super.key});
  @override
  State<ProjScreen> createState() => _ProjScreenState();
}

class _ProjScreenState extends State<ProjScreen> with TickerProviderStateMixin {
  late AnimationController _orbitController;
  late AnimationController _sunPulseController;
  late Animation<double> _sunPulse;
  late AnimationController _popupController;
  late Animation<double> _popupAnim;
  late AnimationController _thrustController;
  late Animation<double> _thrustAnim;
  late AnimationController _futurePulseController;
  late Animation<double> _futurePulse;

  Offset _shipPos = const Offset(80, 0);
  double _shipAngle = 0;
  bool _shipTraveling = false;
  int? _selectedPlanetIndex;
  bool _showPopup = false;
  int _idleTargetIndex = 0;
  Timer? _shipTimer;
  Timer? _idleTimer;
  Timer? _twinkleTimer;
  Timer? _explosionTimer;

  // Explosion
  List<_Particle> _particles = [];
  bool _showExplosion = false;

  final List<Offset> _stars = [];
  final List<double> _starSizes = [];
  final List<double> _twinklePhases = [];
  final Random _rng = Random();

  final List<double> _planetAngles = List.filled(_projects.length, 0.0);

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < 220; i++) {
      _stars.add(Offset(_rng.nextDouble(), _rng.nextDouble()));
      _starSizes.add(_rng.nextDouble() * 1.4 + 0.3);
      _twinklePhases.add(_rng.nextDouble() * 2 * pi);
    }

    _twinkleTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < _twinklePhases.length; i++) {
          _twinklePhases[i] += 0.045;
        }
      });
    });

    _orbitController =
        AnimationController(vsync: this, duration: const Duration(seconds: 80))
          ..addListener(() {
            for (int i = 0; i < _projects.length; i++) {
              final speed = 1.0 / (i + 1) * 3.5;
              _planetAngles[i] = _orbitController.value * speed * 2 * pi;
            }
          })
          ..repeat();

    _sunPulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _sunPulse = Tween<double>(begin: 0.88, end: 1.0).animate(
        CurvedAnimation(parent: _sunPulseController, curve: Curves.easeInOut));

    _popupController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _popupAnim =
        CurvedAnimation(parent: _popupController, curve: Curves.easeOutBack);

    _thrustController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400))
      ..repeat(reverse: true);
    _thrustAnim = Tween<double>(begin: 0.6, end: 1.0).animate(_thrustController);

    _futurePulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);
    _futurePulse = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _futurePulseController, curve: Curves.easeInOut));

    _idleTimer = Timer(const Duration(seconds: 2), _startIdlePatrol);
  }

  Offset _getPlanetOffset(int index) {
    final p = _projects[index];
    final angle = _planetAngles[index];
    return Offset(
        cos(angle) * p.orbitRadius, sin(angle) * p.orbitRadius * 0.38);
  }

  void _startIdlePatrol() {
    if (_shipTraveling || _showPopup) return;
    _flyShipTo(_idleTargetIndex, onArrival: () {
      _idleTargetIndex = (_idleTargetIndex + 1) % _projects.length;
      _idleTimer = Timer(const Duration(seconds: 3), _startIdlePatrol);
    });
  }

  void _flyShipTo(
    int index, {
    VoidCallback? onArrival,
    bool showPopupOnArrival = false,
    bool explodeOnArrival = false,
  }) {
    if (_shipTraveling) return;
    final startPos = _shipPos;
    final steps = 90;
    int step = 0;

    setState(() => _shipTraveling = true);
    _shipTimer?.cancel();
    _shipTimer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      step++;
      final progress =
          Curves.easeInOut.transform((step / steps).clamp(0.0, 1.0));
      final currentTarget = _getPlanetOffset(index);
      final newPos = Offset.lerp(startPos, currentTarget, progress)!;
      final dx = newPos.dx - _shipPos.dx;
      final dy = newPos.dy - _shipPos.dy;

      setState(() {
        _shipPos = newPos;
        if (dx.abs() > 0.1 || dy.abs() > 0.1) _shipAngle = atan2(dy, dx);
      });

      if (step >= steps) {
        t.cancel();
        setState(() => _shipTraveling = false);

        if (explodeOnArrival) {
          _triggerExplosion(index);
        } else if (showPopupOnArrival) {
          Future.delayed(const Duration(milliseconds: 150), () {
            if (mounted) {
              setState(() {
                _showPopup = true;
                _selectedPlanetIndex = index;
              });
              _popupController.forward(from: 0);
            }
          });
        }
        onArrival?.call();
      }
    });
  }

  void _triggerExplosion(int index) {
    final p = _projects[index];
    setState(() {
      _showExplosion = true;
      _particles = _buildParticles(p.glowColor, p.primaryColor);
    });

    double elapsed = 0;
    _explosionTimer?.cancel();
    _explosionTimer =
        Timer.periodic(const Duration(milliseconds: 16), (t) {
      elapsed += 0.016;
      setState(() {
        for (final par in _particles) {
          par.position += par.velocity;
          par.velocity =
              Offset(par.velocity.dx * 0.97, par.velocity.dy * 0.97 + 0.06);
          par.life -= 0.016;
        }
        _particles.removeWhere((par) => par.life <= 0);
      });

      if (_particles.isEmpty || elapsed > 1.4) {
        t.cancel();
        setState(() => _showExplosion = false);
        // Show future popup after explosion settles
        Future.delayed(const Duration(milliseconds: 80), () {
          if (mounted) {
            setState(() {
              _showPopup = true;
              _selectedPlanetIndex = index;
            });
            _popupController.forward(from: 0);
          }
        });
      }
    });
  }

  List<_Particle> _buildParticles(Color glow, Color primary) {
    final list = <_Particle>[];
    // Fast bright burst
    for (int i = 0; i < 45; i++) {
      final a = _rng.nextDouble() * 2 * pi;
      final sp = 2.0 + _rng.nextDouble() * 6.0;
      list.add(_Particle(
        position: Offset.zero,
        velocity: Offset(cos(a) * sp, sin(a) * sp),
        size: 2.0 + _rng.nextDouble() * 5.0,
        color: i % 2 == 0 ? glow : primary,
        life: 0.75 + _rng.nextDouble() * 0.25,
      ));
    }
    // Slow large debris
    for (int i = 0; i < 20; i++) {
      final a = _rng.nextDouble() * 2 * pi;
      final sp = 0.5 + _rng.nextDouble() * 3.0;
      list.add(_Particle(
        position: Offset.zero,
        velocity: Offset(cos(a) * sp, sin(a) * sp),
        size: 4.0 + _rng.nextDouble() * 7.0,
        color: Colors.white.withOpacity(0.85),
        life: 1.0,
      ));
    }
    // Tiny white sparks
    for (int i = 0; i < 35; i++) {
      final a = _rng.nextDouble() * 2 * pi;
      final sp = 5.0 + _rng.nextDouble() * 9.0;
      list.add(_Particle(
        position: Offset.zero,
        velocity: Offset(cos(a) * sp, sin(a) * sp),
        size: 1.0 + _rng.nextDouble() * 2.5,
        color: const Color(0xFFFFF9C4),
        life: 0.4 + _rng.nextDouble() * 0.5,
      ));
    }
    return list;
  }

  void _onPlanetTap(int index) {
    _idleTimer?.cancel();
    _shipTimer?.cancel();
    _closePopup(silent: true);
    setState(() {
      _shipTraveling = false;
      _selectedPlanetIndex = null;
      _showPopup = false;
    });

    final isFuture = _projects[index].isFuture;
    _flyShipTo(
      index,
      showPopupOnArrival: !isFuture,
      explodeOnArrival: isFuture,
      onArrival: () {
        _idleTimer = Timer(const Duration(seconds: 8), _startIdlePatrol);
      },
    );
  }

  void _closePopup({bool silent = false}) {
    if (!_showPopup && !silent) return;
    _popupController.reverse().then((_) {
      if (mounted)
        setState(() {
          _showPopup = false;
          _selectedPlanetIndex = null;
        });
    });
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _sunPulseController.dispose();
    _popupController.dispose();
    _thrustController.dispose();
    _futurePulseController.dispose();
    _shipTimer?.cancel();
    _idleTimer?.cancel();
    _twinkleTimer?.cancel();
    _explosionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: NavBar(activePage: 'Project'),
      body: Stack(
        children: [
          // ── Solar System Canvas ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge(
                  [_orbitController, _sunPulse, _thrustAnim, _futurePulse]),
              builder: (context, _) {
                return LayoutBuilder(builder: (context, constraints) {
                  final sunCenter = Offset(
                      constraints.maxWidth * 0.5, constraints.maxHeight * 0.42);
                  return Stack(children: [
                    // Stars
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter:
                          _StarFieldPainter(_stars, _starSizes, _twinklePhases),
                    ),

                    // Orbit rings
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _OrbitRingPainter(_projects, sunCenter),
                    ),

                    // Sun
                    Positioned(
                      left: sunCenter.dx - 58 * _sunPulse.value,
                      top: sunCenter.dy - 58 * _sunPulse.value,
                      child: Container(
                        width: 116 * _sunPulse.value,
                        height: 116 * _sunPulse.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.3, -0.4),
                            colors: [
                              Color(0xFFFFF9C4),
                              Color(0xFFFFD740),
                              Color(0xFFFF8F00),
                              Color(0xFFBF360C)
                            ],
                            stops: [0.0, 0.35, 0.70, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: const Color(0xFFFFD740).withOpacity(0.55),
                                blurRadius: 50,
                                spreadRadius: 12),
                            BoxShadow(
                                color: const Color(0xFFFF6F00).withOpacity(0.30),
                                blurRadius: 90,
                                spreadRadius: 25),
                          ],
                        ),
                      ),
                    ),

                    // Planets
                    ...List.generate(_projects.length, (i) {
                      final p = _projects[i];
                      final pos = _getPlanetOffset(i);
                      final worldPos = sunCenter + pos;
                      final isSelected = _selectedPlanetIndex == i;

                      return Stack(children: [
                        // Saturn ring
                        if (p.hasSaturnRing)
                          Positioned(
                            left: worldPos.dx - p.planetSize * 1.0,
                            top: worldPos.dy - p.planetSize * 0.18,
                            child: IgnorePointer(
                              child: CustomPaint(
                                size: Size(p.planetSize * 2.0, p.planetSize * 0.36),
                                painter: _RingPainter(p.primaryColor),
                              ),
                            ),
                          ),

                        // Planet
                        Positioned(
                          left: worldPos.dx - p.planetSize / 2 - 4,
                          top: worldPos.dy - p.planetSize / 2 - 4,
                          child: GestureDetector(
                            onTap: () => _onPlanetTap(i),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: SizedBox(
                                width: p.planetSize + 8,
                                height: p.planetSize + 8,
                                child: CustomPaint(
                                  painter: _PlanetPainter(
                                    gradient: p.planetGradient,
                                    glowColor: p.glowColor,
                                    size: p.planetSize + (isSelected ? 6 : 0),
                                    isSelected: isSelected,
                                    hasBands: i == 4,
                                    isFuture: p.isFuture,
                                    futurePulse: p.isFuture ? _futurePulse.value : 0.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Label
                        Positioned(
                          left: worldPos.dx - 40,
                          top: worldPos.dy + p.planetSize / 2 + 6,
                          child: SizedBox(
                            width: 80,
                            child: Text(
                              p.planetLabel,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.isFuture
                                    ? p.primaryColor.withOpacity(0.35)
                                    : p.primaryColor.withOpacity(0.80),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ]);
                    }),

                    // ── Explosion particles ──
                    if (_showExplosion)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _ExplosionOverlayPainter(
                              particles: _particles,
                              origin: sunCenter + _shipPos,
                            ),
                          ),
                        ),
                      ),

                    // Spaceship
                    Positioned(
                      left: sunCenter.dx + _shipPos.dx - 20,
                      top: sunCenter.dy + _shipPos.dy - 18,
                      child: Transform.rotate(
                        angle: _shipAngle,
                        child: CustomPaint(
                          size: const Size(40, 36),
                          painter: _ShipPainter(
                              _shipTraveling ? _thrustAnim.value : 0),
                        ),
                      ),
                    ),

                    // Hint
                    Positioned(
                      bottom: 14,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 7),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white.withOpacity(0.04),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.08)),
                          ),
                          child: Text(
                            '🪐  Click any planet to fly there and explore the project',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.35),
                                fontSize: 11),
                          ),
                        ),
                      ),
                    ),

                    // Music button
                    Positioned(
                      top: 14,
                      right: 14,
                      child: _MusicButton(),
                    ),
                  ]);
                });
              },
            ),
          ),

          // Popup backdrop
          if (_showPopup)
            Positioned.fill(
              child: GestureDetector(
                onTap: _closePopup,
                child: Container(color: Colors.black.withOpacity(0.50)),
              ),
            ),

          // Popup
          if (_showPopup && _selectedPlanetIndex != null)
            Center(
              child: ScaleTransition(
                scale: _popupAnim,
                child: FadeTransition(
                  opacity: _popupAnim,
                  child: GestureDetector(
                    onTap: () {},
                    child: _projects[_selectedPlanetIndex!].isFuture
                        ? _FutureProjectPopup(
                            project: _projects[_selectedPlanetIndex!],
                            onClose: _closePopup,
                          )
                        : _ProjectPopup(
                            project: _projects[_selectedPlanetIndex!],
                            onClose: _closePopup,
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Music Button ───────────────────────────────────────────────────────────────
class _MusicButton extends StatefulWidget {
  @override
  State<_MusicButton> createState() => _MusicButtonState();
}

class _MusicButtonState extends State<_MusicButton>
    with SingleTickerProviderStateMixin {
  bool _playing = false;
  bool _hovered = false;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.85, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _toggle() async {
    if (!_playing) {
      final uri = Uri.parse('https://youtu.be/e3YzmjmAGoI?si=H8L_Lij6cD9t428O');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        setState(() => _playing = true);
      }
    } else {
      setState(() => _playing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              color: _playing
                  ? const Color(0xFF00C6FF).withOpacity(0.15)
                  : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: _playing
                    ? const Color(0xFF00C6FF).withOpacity(0.6 * _pulse.value)
                    : Colors.white.withOpacity(_hovered ? 0.25 : 0.10),
                width: 1.2,
              ),
              boxShadow: _playing
                  ? [
                      BoxShadow(
                          color: const Color(0xFF00C6FF)
                              .withOpacity(0.2 * _pulse.value),
                          blurRadius: 16)
                    ]
                  : [],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                _playing ? Icons.music_note_rounded : Icons.music_off_rounded,
                color:
                    _playing ? const Color(0xFF00C6FF) : Colors.white38,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                _playing ? 'Space Music ♪' : 'Play Space Music',
                style: TextStyle(
                  color: _playing
                      ? const Color(0xFF00C6FF)
                      : Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Painters ──────────────────────────────────────────────────────────────────
class _StarFieldPainter extends CustomPainter {
  final List<Offset> stars;
  final List<double> sizes;
  final List<double> phases;
  _StarFieldPainter(this.stars, this.sizes, this.phases);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < stars.length; i++) {
      final opacity = (sin(phases[i]) * 0.3 + 0.55).clamp(0.1, 1.0);
      canvas.drawCircle(
        Offset(stars[i].dx * size.width, stars[i].dy * size.height),
        sizes[i],
        Paint()..color = Colors.white.withOpacity(opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter old) => true;
}

class _OrbitRingPainter extends CustomPainter {
  final List<_Project> projects;
  final Offset sunCenter;
  _OrbitRingPainter(this.projects, this.sunCenter);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in projects) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      paint.color = Colors.white.withOpacity(0.07);
      canvas.drawOval(
        Rect.fromCenter(
            center: sunCenter,
            width: p.orbitRadius * 2,
            height: p.orbitRadius * 2 * 0.38),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitRingPainter old) => false;
}

class _RingPainter extends CustomPainter {
  final Color color;
  _RingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..color = color.withOpacity(0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.04, size.height * 0.1,
          size.width * 0.92, size.height * 0.8),
      Paint()
        ..color = color.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}

// ── Future Project Popup ───────────────────────────────────────────────────────
class _FutureProjectPopup extends StatefulWidget {
  final _Project project;
  final VoidCallback onClose;
  const _FutureProjectPopup(
      {required this.project, required this.onClose});

  @override
  State<_FutureProjectPopup> createState() =>
      _FutureProjectPopupState();
}

class _FutureProjectPopupState extends State<_FutureProjectPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerCtrl;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _shimmer = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, _) {
        return Container(
          width: 400,
          margin: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                p.primaryColor.withOpacity(0.08),
                const Color(0xFF001020).withOpacity(0.96),
                Colors.black.withOpacity(0.94),
              ],
            ),
            border: Border.all(
              color: p.primaryColor.withOpacity(0.20 + _shimmer.value * 0.22),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: p.glowColor
                    .withOpacity(0.12 + _shimmer.value * 0.14),
                blurRadius: 65,
                spreadRadius: 10,
              ),
              BoxShadow(
                  color: Colors.black.withOpacity(0.65), blurRadius: 30),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Close
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: widget.onClose,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.05),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.12)),
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white54, size: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Planet preview
                  SizedBox(
                    width: 88,
                    height: 88,
                    child: CustomPaint(
                      painter: _PlanetPainter(
                        gradient: p.planetGradient,
                        glowColor: p.glowColor,
                        size: 76,
                        isSelected: false,
                        isFuture: true,
                        futurePulse: _shimmer.value,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Planet badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: p.primaryColor.withOpacity(0.08),
                      border: Border.all(
                          color: p.primaryColor.withOpacity(
                              0.25 + _shimmer.value * 0.22)),
                    ),
                    child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: p.primaryColor.withOpacity(0.65))),
                          const SizedBox(width: 6),
                          Text(p.planetLabel,
                              style: TextStyle(
                                  color: p.primaryColor.withOpacity(0.65),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5)),
                        ]),
                  ),

                  const SizedBox(height: 18),

                  // Title
                  Text(
                    'Future Project',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.88),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(
                            color: p.glowColor.withOpacity(
                                0.35 + _shimmer.value * 0.30),
                            blurRadius: 18)
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(children: [
                    Expanded(
                        child: Divider(
                            color: Colors.white.withOpacity(0.06),
                            thickness: 1)),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('✦',
                          style: TextStyle(
                              color: p.primaryColor.withOpacity(0.45),
                              fontSize: 9)),
                    ),
                    Expanded(
                        child: Divider(
                            color: Colors.white.withOpacity(0.06),
                            thickness: 1)),
                  ]),

                  const SizedBox(height: 14),

                  Text(
                    'This planet is still being formed.\nSomething extraordinary is in the making…',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.42),
                      fontSize: 13,
                      height: 1.72,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // COMING SOON badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: p.primaryColor.withOpacity(0.07),
                      border: Border.all(
                        color: p.primaryColor.withOpacity(
                            0.22 + _shimmer.value * 0.38),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: p.glowColor.withOpacity(
                              0.08 + _shimmer.value * 0.18),
                          blurRadius: 22,
                        ),
                      ],
                    ),
                    child: Text(
                      '⏳  COMING SOON',
                      style: TextStyle(
                        color: p.primaryColor.withOpacity(
                            0.55 + _shimmer.value * 0.28),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    'Tap outside to close',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.17),
                        fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Project popup ──────────────────────────────────────────────────────────────
class _ProjectPopup extends StatelessWidget {
  final _Project project;
  final VoidCallback onClose;
  const _ProjectPopup({required this.project, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 520,
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            project.primaryColor.withOpacity(0.15),
            const Color(0xFF001830).withOpacity(0.93),
            Colors.black.withOpacity(0.90),
          ],
        ),
        border:
            Border.all(color: project.primaryColor.withOpacity(0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
              color: project.glowColor.withOpacity(0.28),
              blurRadius: 55,
              spreadRadius: 5),
          BoxShadow(
              color: Colors.black.withOpacity(0.6), blurRadius: 30),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: 200,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(project.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              project.primaryColor.withOpacity(0.35),
                              const Color(0xFF001020)
                            ],
                          ),
                        ),
                        child: Center(
                          child: CustomPaint(
                            size: const Size(80, 80),
                            painter: _PlanetPainter(
                              gradient: project.planetGradient,
                              glowColor: project.glowColor,
                              size: 80,
                              isSelected: false,
                              hasBands: project.planetLabel == 'Jupiter',
                            ),
                          ),
                        ),
                      )),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 80,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.80)
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: project.primaryColor.withOpacity(0.18),
                    border: Border.all(
                        color: project.primaryColor.withOpacity(0.60)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: project.primaryColor)),
                    const SizedBox(width: 6),
                    Text(project.planetLabel,
                        style: TextStyle(
                            color: project.primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5)),
                  ]),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: onClose,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.55),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.18)),
                    ),
                    child:
                        const Icon(Icons.close, color: Colors.white70, size: 15),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(project.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      shadows: [
                        Shadow(
                            color: project.glowColor.withOpacity(0.5),
                            blurRadius: 12)
                      ],
                    )),
                const SizedBox(height: 5),
                Container(
                    width: 36,
                    height: 2.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: project.primaryColor,
                      boxShadow: [
                        BoxShadow(
                            color: project.glowColor.withOpacity(0.6),
                            blurRadius: 8)
                      ],
                    )),
                const SizedBox(height: 10),
                Text(project.description,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.68),
                        fontSize: 13,
                        height: 1.65)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: project.tech.split(' · ').map((t) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: project.primaryColor.withOpacity(0.10),
                          border: Border.all(
                              color:
                                  project.primaryColor.withOpacity(0.28)),
                        ),
                        child: Text(t,
                            style: TextStyle(
                                color: project.primaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      )).toList(),
                ),
                const SizedBox(height: 16),
                Divider(
                    color: Colors.white.withOpacity(0.07), thickness: 1),
                const SizedBox(height: 12),
                Row(children: [
                  _PopupBtn(
                    label: 'View Project',
                    icon: Icons.open_in_new_rounded,
                    color: project.primaryColor,
                    glowColor: project.glowColor,
                    filled: true,
                    onTap: () async {
                      final uri = Uri.parse(project.link);
                      if (await canLaunchUrl(uri))
                        launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                    },
                  ),
                  const SizedBox(width: 10),
                  _PopupBtn(
                      label: 'Code',
                      icon: Icons.code_rounded,
                      color: project.primaryColor,
                      glowColor: project.glowColor,
                      filled: false,
                      onTap: () {}),
                  const Spacer(),
                  Text('Tap outside to close',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.22),
                          fontSize: 10)),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _PopupBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color, glowColor;
  final bool filled;
  final VoidCallback onTap;
  const _PopupBtn(
      {required this.label,
      required this.icon,
      required this.color,
      required this.glowColor,
      required this.filled,
      required this.onTap});
  @override
  State<_PopupBtn> createState() => _PopupBtnState();
}

class _PopupBtnState extends State<_PopupBtn> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: widget.filled
                ? widget.color.withOpacity(_hovered ? 1.0 : 0.85)
                : Colors.transparent,
            border: Border.all(
                color: widget.color.withOpacity(_hovered ? 1.0 : 0.5),
                width: 1.2),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                        color: widget.glowColor.withOpacity(0.4),
                        blurRadius: 14)
                  ]
                : [],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon,
                size: 13,
                color: widget.filled ? Colors.black : widget.color),
            const SizedBox(width: 6),
            Text(widget.label,
                style: TextStyle(
                    color: widget.filled ? Colors.black : widget.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
