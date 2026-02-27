import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../widget/navbar.dart';
import 'dart:ui';

// ── Space background ──────────────────────────────────────────────────────────

class _Star {
  final double x, y, radius, twinkleSpeed;
  double opacity;
  bool increasing;
  _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.twinkleSpeed,
    required this.opacity,
    required this.increasing,
  });
}

class _Spaceship {
  double x, y, speedX, speedY, angle;
  final double size;
  _Spaceship({
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.angle,
    required this.size,
  });
}

// ── Comet ──────────────────────────────────────────────────────────────────────

class _Comet {
  double x, y, speedX, speedY;
  final double length, opacity;
  _Comet({
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.length,
    required this.opacity,
  });
}

class _SpacePainter extends CustomPainter {
  final List<_Star> stars;
  final List<_Spaceship> ships;
  final List<_Comet> comets;
  final double glowPulse;
  _SpacePainter(this.stars, this.ships, this.comets, this.glowPulse);

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle nebula gradient in background
    final nebulaPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.2),
        radius: 0.8,
        colors: [
          const Color(0xFF0D1B3E).withOpacity(0.6),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), nebulaPaint);

    final nebulaPaint2 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.6, 0.5),
        radius: 0.6,
        colors: [
          const Color(0xFF1A0A2E).withOpacity(0.4),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), nebulaPaint2);

    // Stars with colored tints
    for (final star in stars) {
      final sx = star.x * size.width;
      final sy = star.y * size.height;

      // Glow halo
      canvas.drawCircle(
        Offset(sx, sy),
        star.radius * 3,
        Paint()
          ..color = Colors.white.withOpacity(star.opacity * 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      // Core
      canvas.drawCircle(
        Offset(sx, sy),
        star.radius,
        Paint()..color = Colors.white.withOpacity(star.opacity),
      );
    }

    // Comets
    for (final comet in comets) {
      final cx = comet.x * size.width;
      final cy = comet.y * size.height;
      final angle = atan2(comet.speedY, comet.speedX);
      final tailX = cx - cos(angle) * comet.length;
      final tailY = cy - sin(angle) * comet.length;

      final cometPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withOpacity(0.0),
            const Color(0xFF80D8FF).withOpacity(comet.opacity),
            Colors.white.withOpacity(comet.opacity * 0.9),
          ],
        ).createShader(Rect.fromPoints(Offset(tailX, tailY), Offset(cx, cy)))
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      canvas.drawLine(Offset(tailX, tailY), Offset(cx, cy), cometPaint);

      // Comet head glow
      canvas.drawCircle(
        Offset(cx, cy),
        2.5,
        Paint()
          ..color = Colors.white.withOpacity(comet.opacity * 0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // Spaceships
    for (final ship in ships) {
      canvas.save();
      canvas.translate(ship.x * size.width, ship.y * size.height);
      canvas.rotate(ship.angle);

      // Engine trail
      canvas.drawPath(
        Path()
          ..moveTo(-ship.size * 2.5, -ship.size * 0.25)
          ..lineTo(-ship.size * 0.6, 0)
          ..lineTo(-ship.size * 2.5, ship.size * 0.25)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFF00CFFF).withOpacity(0.0),
              const Color(0xFF299FF1).withOpacity(0.6),
            ],
          ).createShader(
            Rect.fromLTWH(
              -ship.size * 2.5,
              -ship.size * 0.3,
              ship.size * 2.5,
              ship.size * 0.6,
            ),
          ),
      );

      // Glow aura
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: ship.size * 2.2,
          height: ship.size * 0.8,
        ),
        Paint()
          ..color = const Color(0xFF299FF1).withOpacity(0.25)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, ship.size),
      );

      // Body
      canvas.drawPath(
        Path()
          ..moveTo(ship.size * 1.1, 0)
          ..lineTo(-ship.size * 0.6, -ship.size * 0.45)
          ..lineTo(-ship.size * 0.9, 0)
          ..lineTo(-ship.size * 0.6, ship.size * 0.45)
          ..close(),
        Paint()..color = const Color(0xFFD0EEFF),
      );

      // Cockpit
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(ship.size * 0.1, 0),
          width: ship.size * 0.7,
          height: ship.size * 0.4,
        ),
        Paint()..color = const Color(0xFF80D8FF).withOpacity(0.9),
      );

      // Wings
      final wp = Paint()..color = const Color(0xFF90CAF9);
      canvas.drawPath(
        Path()
          ..moveTo(ship.size * 0.1, -ship.size * 0.45)
          ..lineTo(-ship.size * 0.5, -ship.size * 1.1)
          ..lineTo(-ship.size * 0.85, -ship.size * 0.45)
          ..close(),
        wp,
      );
      canvas.drawPath(
        Path()
          ..moveTo(ship.size * 0.1, ship.size * 0.45)
          ..lineTo(-ship.size * 0.5, ship.size * 1.1)
          ..lineTo(-ship.size * 0.85, ship.size * 0.45)
          ..close(),
        wp,
      );

      // Engine
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-ship.size * 0.85, 0),
          width: ship.size * 0.3,
          height: ship.size * 0.35,
        ),
        Paint()..color = const Color(0xFF42A5F5),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SpacePainter old) => true;
}

// ── Data ──────────────────────────────────────────────────────────────────────

class _PhotoItem {
  final String imagePath;
  final String title;
  final String description;
  const _PhotoItem({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

// ── Screen ────────────────────────────────────────────────────────────────────

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with TickerProviderStateMixin {
  // Space
  final List<_Star> _stars = [];
  final List<_Spaceship> _ships = [];
  final List<_Comet> _comets = [];
  final Random _random = Random();
  Timer? _starTimer, _shipTimer, _cometTimer;

  // Glow pulse animation
  late AnimationController _glowController;
  late Animation<double> _glowAnim;

  // Section title reveal
  late AnimationController _titleRevealController;
  late Animation<double> _titleRevealAnim;

  // Card hover state
  int? _hoveredSideIndex;

  final List<_PhotoItem> _photos = const [
    _PhotoItem(
      imagePath: 'assets/images/p1.jpg',
      title: 'Outside My Home Country',
      description:
          'First waves, first wonder. Australia welcomed me with the thrill of discovery and the calm of the sea. A journey beyond borders, where excitement met serenity.',
    ),
    _PhotoItem(
      imagePath: 'assets/images/p2.jpg',
      title: 'Adventure Kier',
      description:
          "Wandering through city lights and unfamiliar streets, I chase inspiration in every skyline. Each journey fills me with wonder, proof that adventure isn't just found, it's lived...",
    ),
    _PhotoItem(
      imagePath: 'assets/images/p3.jpg',
      title: 'One Identity',
      description:
          'Across oceans and borders, I found the same heartbeat of life. Different lands, different faces yet one rhythm, one story. In that truth, I stand confident: my identity is mine, but it belongs to the world we share.',
    ),
    _PhotoItem(
      imagePath: 'assets/images/p4.jpg',
      title: 'Exploring Myself',
      description:
          "Each journey became a mirror, showing me pieces of who I am. Standing by the beach, I felt the calm of the waves and the wonder of horizons that never end. Traveling taught me that exploring the world is also exploring myself every city, every shore, a step closer to understanding the person I'm becoming.",
    ),
    _PhotoItem(
      imagePath: 'assets/images/p5.jpg',
      title: 'Different Understanding of Success',
      description:
          "Looking at the Brisbane skyline, I realized success isn't measured only by titles or trophies. For me, it's the quiet victories growth, resilience, and the courage to keep moving forward. Success is not a destination, but the view you gain when you rise above challenges.",
    ),
    _PhotoItem(
      imagePath: 'assets/images/p6.jpg',
      title: 'Defining Consistency',
      description:
          "Consistency is not perfection, it's the steady rhythm of effort, the quiet discipline that builds strength over time. In every step, every choice, I define success not by speed, but by the courage to keep going.",
    ),
  ];

  int _centerIndex = 0;
  int? _modalIndex;
  bool _modalVisible = false;

  late AnimationController _carouselController;
  late AnimationController _modalController;

  late Animation<double> _centerScale, _centerOpacity, _centerSlideY;
  late Animation<double> _sideOpacity, _sideScale;
  late Animation<double> _outerOpacity, _outerScale;
  late Animation<double> _modalScale, _modalOpacity;

  @override
  void initState() {
    super.initState();

    // Stars
    for (int i = 0; i < 180; i++) {
      _stars.add(
        _Star(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          radius: _random.nextDouble() * 1.4 + 0.3,
          twinkleSpeed: _random.nextDouble() * 0.015 + 0.005,
          opacity: _random.nextDouble(),
          increasing: _random.nextBool(),
        ),
      );
    }

    // Ships
    for (int i = 0; i < 3; i++) _spawnShip();

    // Comets
    for (int i = 0; i < 2; i++) _spawnComet();

    _starTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        for (final s in _stars) {
          if (s.increasing) {
            s.opacity += s.twinkleSpeed;
            if (s.opacity >= 1.0) {
              s.opacity = 1.0;
              s.increasing = false;
            }
          } else {
            s.opacity -= s.twinkleSpeed;
            if (s.opacity <= 0.1) {
              s.opacity = 0.1;
              s.increasing = true;
            }
          }
        }
      });
    });

    _shipTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted) return;
      setState(() {
        for (int i = _ships.length - 1; i >= 0; i--) {
          _ships[i].x += _ships[i].speedX;
          _ships[i].y += _ships[i].speedY;
          if (_ships[i].x > 1.2 ||
              _ships[i].x < -0.2 ||
              _ships[i].y > 1.2 ||
              _ships[i].y < -0.2) {
            _ships.removeAt(i);
            _spawnShip();
          }
        }

        for (int i = _comets.length - 1; i >= 0; i--) {
          _comets[i].x += _comets[i].speedX;
          _comets[i].y += _comets[i].speedY;
          if (_comets[i].x > 1.3 ||
              _comets[i].x < -0.3 ||
              _comets[i].y > 1.3 ||
              _comets[i].y < -0.3) {
            _comets.removeAt(i);
            Future.delayed(
              Duration(seconds: _random.nextInt(4) + 2),
              () {
                if (mounted) setState(() => _spawnComet());
              },
            );
          }
        }
      });
    });

    // Glow pulse
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Section title reveal
    _titleRevealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _titleRevealAnim = CurvedAnimation(
      parent: _titleRevealController,
      curve: Curves.easeOutCubic,
    );
    _titleRevealController.forward();

    // Carousel
    _carouselController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _centerScale = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(parent: _carouselController, curve: Curves.easeOutCubic),
    );
    _centerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _carouselController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );
    _centerSlideY = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(parent: _carouselController, curve: Curves.easeOutCubic),
    );
    _sideOpacity = Tween<double>(begin: 0.8, end: 0.55).animate(
      CurvedAnimation(parent: _carouselController, curve: Curves.easeOutCubic),
    );
    _sideScale = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _carouselController, curve: Curves.easeOutCubic),
    );
    _outerOpacity = Tween<double>(begin: 0.6, end: 0.32).animate(
      CurvedAnimation(parent: _carouselController, curve: Curves.easeOutCubic),
    );
    _outerScale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _carouselController, curve: Curves.easeOutCubic),
    );
    _carouselController.value = 1.0;

    // Modal
    _modalController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _modalScale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _modalController, curve: Curves.easeOutCubic),
    );
    _modalOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _modalController, curve: Curves.easeOut),
    );
  }

  void _spawnShip() {
    final edge = _random.nextInt(4);
    double x = 0, y = 0, angle = 0, speedX = 0, speedY = 0;
    final speed = _random.nextDouble() * 0.0012 + 0.0004;
    switch (edge) {
      case 0:
        x = -0.1;
        y = _random.nextDouble();
        angle = _random.nextDouble() * 0.4 - 0.2;
        speedX = speed;
        speedY = (_random.nextDouble() - 0.5) * speed * 0.5;
        break;
      case 1:
        x = 1.1;
        y = _random.nextDouble();
        angle = pi + _random.nextDouble() * 0.4 - 0.2;
        speedX = -speed;
        speedY = (_random.nextDouble() - 0.5) * speed * 0.5;
        break;
      case 2:
        x = _random.nextDouble();
        y = -0.1;
        angle = pi / 2 + _random.nextDouble() * 0.4 - 0.2;
        speedX = (_random.nextDouble() - 0.5) * speed * 0.5;
        speedY = speed;
        break;
      default:
        x = _random.nextDouble();
        y = 1.1;
        angle = -pi / 2 + _random.nextDouble() * 0.4 - 0.2;
        speedX = (_random.nextDouble() - 0.5) * speed * 0.5;
        speedY = -speed;
        break;
    }
    _ships.add(
      _Spaceship(
        x: x,
        y: y,
        speedX: speedX,
        speedY: speedY,
        angle: angle,
        size: _random.nextDouble() * 6 + 6,
      ),
    );
  }

  void _spawnComet() {
    // Comets always come from top-left area and go diagonally
    final speed = _random.nextDouble() * 0.006 + 0.004;
    _comets.add(
      _Comet(
        x: _random.nextDouble() * 0.4,
        y: _random.nextDouble() * 0.3,
        speedX: speed,
        speedY: speed * (0.3 + _random.nextDouble() * 0.4),
        length: _random.nextDouble() * 80 + 60,
        opacity: _random.nextDouble() * 0.5 + 0.4,
      ),
    );
  }

  @override
  void dispose() {
    _starTimer?.cancel();
    _shipTimer?.cancel();
    _cometTimer?.cancel();
    _glowController.dispose();
    _titleRevealController.dispose();
    _carouselController.dispose();
    _modalController.dispose();
    super.dispose();
  }

  int _idx(int offset) =>
      (_centerIndex + offset + _photos.length * 100) % _photos.length;

  void _go(int newIndex) {
    setState(() => _centerIndex = newIndex);
    _carouselController.forward(from: 0);
  }

  Future<void> _openModal(int index) async {
    setState(() {
      _modalIndex = index;
      _modalVisible = true;
    });
    _modalController.forward(from: 0);
  }

  Future<void> _closeModal() async {
    await _modalController.reverse();
    setState(() {
      _modalVisible = false;
      _modalIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final availH = size.height - 180;
    final centerH = availH * 0.88;
    final centerW = centerH * (9 / 16);
    final innerW = size.width * 0.16;
    final innerH = innerW * (9 / 16);
    final outerW = size.width * 0.12;
    final outerH = outerW * (9 / 16);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: NavBar(activePage: 'About'),
      body: Stack(
        children: [
          // Space background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowAnim,
              builder: (_, __) => CustomPaint(
                painter: _SpacePainter(_stars, _ships, _comets, _glowAnim.value),
              ),
            ),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Section Label ──────────────────────────────────────────────
              AnimatedBuilder(
                animation: _titleRevealAnim,
                builder: (_, __) => Opacity(
                  opacity: _titleRevealAnim.value,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - _titleRevealAnim.value)),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 4),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildDividerLine(),
                              const SizedBox(width: 14),
                              const Text(
                                'MY STORY',
                                style: TextStyle(
                                  color: Color(0xFF00C6FF),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 4.5,
                                ),
                              ),
                              const SizedBox(width: 14),
                              _buildDividerLine(),
                            ],
                          ),
                          const SizedBox(height: 6),
                          AnimatedBuilder(
                            animation: _glowAnim,
                            builder: (_, __) => Text(
                              'Chapters of a Journey',
                              style: TextStyle(
                                color: Colors.white
                                    .withOpacity(0.3 + _glowAnim.value * 0.2),
                                fontSize: 13,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Carousel ───────────────────────────────────────────────────
              Expanded(
                child: AnimatedBuilder(
                  animation: _carouselController,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // OUTER LEFT
                        GestureDetector(
                          onTap: () => _go(_idx(-2)),
                          child: MouseRegion(
                            onEnter: (_) =>
                                setState(() => _hoveredSideIndex = -2),
                            onExit: (_) =>
                                setState(() => _hoveredSideIndex = null),
                            child: AnimatedScale(
                              scale: _hoveredSideIndex == -2 ? 1.03 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Transform.scale(
                                scale: _outerScale.value,
                                child: Opacity(
                                  opacity: _outerOpacity.value,
                                  child: _cardWithLabel(
                                    _photos[_idx(-2)],
                                    outerW,
                                    outerH,
                                    isHovered: _hoveredSideIndex == -2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        // INNER LEFT
                        GestureDetector(
                          onTap: () => _go(_idx(-1)),
                          child: MouseRegion(
                            onEnter: (_) =>
                                setState(() => _hoveredSideIndex = -1),
                            onExit: (_) =>
                                setState(() => _hoveredSideIndex = null),
                            child: AnimatedScale(
                              scale: _hoveredSideIndex == -1 ? 1.03 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Transform.scale(
                                scale: _sideScale.value,
                                child: Opacity(
                                  opacity: _sideOpacity.value,
                                  child: _cardWithLabel(
                                    _photos[_idx(-1)],
                                    innerW,
                                    innerH,
                                    isHovered: _hoveredSideIndex == -1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 20),

                        // CENTER — with neon glow border
                        Transform.translate(
                          offset: Offset(0, _centerSlideY.value),
                          child: Transform.scale(
                            scale: _centerScale.value,
                            child: Opacity(
                              opacity: _centerOpacity.value,
                              child: GestureDetector(
                                onTap: () => _openModal(_centerIndex),
                                child: AnimatedBuilder(
                                  animation: _glowAnim,
                                  builder: (_, __) {
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Glowing border container
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF00C6FF)
                                                    .withOpacity(
                                                        0.25 * _glowAnim.value),
                                                blurRadius: 30,
                                                spreadRadius: 4,
                                              ),
                                              BoxShadow(
                                                color: const Color(0xFF0077FF)
                                                    .withOpacity(
                                                        0.15 * _glowAnim.value),
                                                blurRadius: 60,
                                                spreadRadius: 10,
                                              ),
                                            ],
                                          ),
                                          child: Stack(
                                            children: [
                                              SizedBox(
                                                width: centerW,
                                                height: centerH,
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                  child: Image.asset(
                                                    _photos[_centerIndex]
                                                        .imagePath,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, __, ___) =>
                                                        _placeholder(
                                                      _photos[_centerIndex]
                                                          .title,
                                                      true,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // Tap hint overlay
                                              Positioned(
                                                bottom: 14,
                                                right: 14,
                                                child: AnimatedOpacity(
                                                  opacity:
                                                      0.6 * _glowAnim.value,
                                                  duration: const Duration(
                                                      milliseconds: 300),
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 5),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withOpacity(0.55),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                      border: Border.all(
                                                        color: const Color(
                                                                0xFF00C6FF)
                                                            .withOpacity(0.5),
                                                        width: 0.8,
                                                      ),
                                                    ),
                                                    child: const Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .open_in_full_rounded,
                                                          color:
                                                              Color(0xFF00C6FF),
                                                          size: 9,
                                                        ),
                                                        SizedBox(width: 4),
                                                        Text(
                                                          'READ MORE',
                                                          style: TextStyle(
                                                            color: Color(
                                                                0xFF00C6FF),
                                                            fontSize: 8,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            letterSpacing: 1.5,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // Neon border overlay
                                              Positioned.fill(
                                                child: IgnorePointer(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              3),
                                                      border: Border.all(
                                                        color: const Color(
                                                                0xFF00C6FF)
                                                            .withOpacity(
                                                                0.35 *
                                                                    _glowAnim
                                                                        .value),
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        // Title with glowing dot
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 600),
                                              width: 5,
                                              height: 5,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: const Color(0xFF00C6FF),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color:
                                                        const Color(0xFF00C6FF)
                                                            .withOpacity(
                                                                _glowAnim
                                                                    .value),
                                                    blurRadius: 6,
                                                    spreadRadius: 1,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 350),
                                              child: Text(
                                                _photos[_centerIndex].title,
                                                key: ValueKey(_centerIndex),
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 20),

                        // INNER RIGHT
                        GestureDetector(
                          onTap: () => _go(_idx(1)),
                          child: MouseRegion(
                            onEnter: (_) =>
                                setState(() => _hoveredSideIndex = 1),
                            onExit: (_) =>
                                setState(() => _hoveredSideIndex = null),
                            child: AnimatedScale(
                              scale: _hoveredSideIndex == 1 ? 1.03 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Transform.scale(
                                scale: _sideScale.value,
                                child: Opacity(
                                  opacity: _sideOpacity.value,
                                  child: _cardWithLabel(
                                    _photos[_idx(1)],
                                    innerW,
                                    innerH,
                                    isHovered: _hoveredSideIndex == 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        // OUTER RIGHT
                        GestureDetector(
                          onTap: () => _go(_idx(2)),
                          child: MouseRegion(
                            onEnter: (_) =>
                                setState(() => _hoveredSideIndex = 2),
                            onExit: (_) =>
                                setState(() => _hoveredSideIndex = null),
                            child: AnimatedScale(
                              scale: _hoveredSideIndex == 2 ? 1.03 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Transform.scale(
                                scale: _outerScale.value,
                                child: Opacity(
                                  opacity: _outerOpacity.value,
                                  child: _cardWithLabel(
                                    _photos[_idx(2)],
                                    outerW,
                                    outerH,
                                    isHovered: _hoveredSideIndex == 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // ── Enhanced dot indicators ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_photos.length, (i) {
                    final active = i == _centerIndex;
                    return GestureDetector(
                      onTap: () => _go(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 22 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF00C6FF)
                              : Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF00C6FF)
                                        .withOpacity(0.6),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : [],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),

          // ── Modal ──────────────────────────────────────────────────────────
          if (_modalVisible && _modalIndex != null)
            AnimatedBuilder(
              animation: _modalController,
              builder: (context, _) => Opacity(
                opacity: _modalOpacity.value,
                child: GestureDetector(
                  onTap: _closeModal,
                  child: Container(
                    color:
                        Colors.black.withOpacity(0.78 * _modalOpacity.value),
                    child: Center(
                      child: Transform.scale(
                        scale: _modalScale.value,
                        child: GestureDetector(
                          onTap: () {},
                          child: _buildNotebookModal(
                            _photos[_modalIndex!],
                            size,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDividerLine() {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, __) => Container(
        width: 40,
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              const Color(0xFF00C6FF).withOpacity(0.5 + _glowAnim.value * 0.3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardWithLabel(
    _PhotoItem photo,
    double w,
    double h, {
    bool isHovered = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: w,
          height: h,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  photo.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholder(photo.title, false),
                ),
                // Darken overlay
                Container(color: Colors.black.withOpacity(0.1)),
                // Hover shimmer overlay
                AnimatedOpacity(
                  opacity: isHovered ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF00C6FF).withOpacity(0.15),
                          Colors.transparent,
                          const Color(0xFF0055FF).withOpacity(0.08),
                        ],
                      ),
                    ),
                  ),
                ),
                // Hover border
                if (isHovered)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: const Color(0xFF00C6FF).withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: w,
          child: Text(
            photo.title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isHovered
                  ? const Color(0xFF00C6FF).withOpacity(0.8)
                  : Colors.white.withOpacity(0.45),
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _placeholder(String title, bool large) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00C6FF), Color(0xFF003580)],
        ),
      ),
      child: Center(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: large ? 13 : 9,
          ),
        ),
      ),
    );
  }

  Widget _buildNotebookModal(_PhotoItem photo, Size size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: AnimatedBuilder(
          animation: _glowAnim,
          builder: (_, __) => Container(
            width: size.width * 0.75,
            height: size.height * 0.52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF00C6FF).withOpacity(0.14),
                  const Color(0xFF003EA0).withOpacity(0.20),
                  Colors.black.withOpacity(0.60),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF00C6FF)
                    .withOpacity(0.12 + _glowAnim.value * 0.08),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00C6FF)
                      .withOpacity(0.08 + _glowAnim.value * 0.07),
                  blurRadius: 60,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: [
                // Image side
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(20),
                  ),
                  child: SizedBox(
                    width: size.width * 0.30,
                    height: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          photo.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _placeholder(photo.title, true),
                        ),
                        // Subtle cyan tint overlay on image
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF00C6FF).withOpacity(0.08),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerRight,
                                end: Alignment.centerLeft,
                                colors: [
                                  Colors.black.withOpacity(0.55),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF00C6FF).withOpacity(0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                // Text side
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: GestureDetector(
                            onTap: _closeModal,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.07),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.15),
                                ),
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                color: Colors.white.withOpacity(0.7),
                                size: 15,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF00C6FF).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(0xFF00C6FF).withOpacity(0.35),
                            ),
                          ),
                          child: const Text(
                            'ABOUT ME',
                            style: TextStyle(
                              color: Color(0xFF00C6FF),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          photo.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 32,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF00C6FF),
                                Color(0xFF0055FF),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(1),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFF00C6FF).withOpacity(0.6),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          photo.description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.68),
                            fontSize: 13.5,
                            height: 1.75,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF00C6FF),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00C6FF)
                                        .withOpacity(_glowAnim.value),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tap outside to close',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.25),
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}