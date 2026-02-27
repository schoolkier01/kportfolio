import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../widget/navbar.dart';

class _Star {
  final double x, y, radius, twinkleSpeed;
  double opacity;
  bool increasing;
  _Star({required this.x, required this.y, required this.radius,
      required this.twinkleSpeed, required this.opacity, required this.increasing});
}

class _Spaceship {
  double x, y, speedX, speedY, angle;
  final double size;
  _Spaceship({required this.x, required this.y, required this.speedX,
      required this.speedY, required this.angle, required this.size});
}

class _SpacePainter extends CustomPainter {
  final List<_Star> stars;
  final List<_Spaceship> ships;
  _SpacePainter(this.stars, this.ships);

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      canvas.drawCircle(Offset(star.x * size.width, star.y * size.height), star.radius * 2.5,
          Paint()..color = Colors.white.withValues(alpha: star.opacity * 0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
      canvas.drawCircle(Offset(star.x * size.width, star.y * size.height), star.radius,
          Paint()..color = Colors.white.withValues(alpha: star.opacity));
    }
    for (final ship in ships) {
      canvas.save();
      canvas.translate(ship.x * size.width, ship.y * size.height);
      canvas.rotate(ship.angle);
      canvas.drawPath(
        Path()..moveTo(-ship.size * 2.5, -ship.size * 0.25)..lineTo(-ship.size * 0.6, 0)..lineTo(-ship.size * 2.5, ship.size * 0.25)..close(),
        Paint()..shader = LinearGradient(colors: [const Color(0xFF00CFFF).withValues(alpha: 0.0), const Color(0xFF299FF1).withValues(alpha: 0.6)])
            .createShader(Rect.fromLTWH(-ship.size * 2.5, -ship.size * 0.3, ship.size * 2.5, ship.size * 0.6)),
      );
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: ship.size * 2.2, height: ship.size * 0.8),
          Paint()..color = const Color(0xFF299FF1).withValues(alpha: 0.25)..maskFilter = MaskFilter.blur(BlurStyle.normal, ship.size));
      canvas.drawPath(
        Path()..moveTo(ship.size * 1.1, 0)..lineTo(-ship.size * 0.6, -ship.size * 0.45)..lineTo(-ship.size * 0.9, 0)..lineTo(-ship.size * 0.6, ship.size * 0.45)..close(),
        Paint()..color = const Color(0xFFD0EEFF),
      );
      canvas.drawOval(Rect.fromCenter(center: Offset(ship.size * 0.1, 0), width: ship.size * 0.7, height: ship.size * 0.4),
          Paint()..color = const Color(0xFF80D8FF).withValues(alpha: 0.9));
      final wingP = Paint()..color = const Color(0xFF90CAF9);
      canvas.drawPath(Path()..moveTo(ship.size * 0.1, -ship.size * 0.45)..lineTo(-ship.size * 0.5, -ship.size * 1.1)..lineTo(-ship.size * 0.85, -ship.size * 0.45)..close(), wingP);
      canvas.drawPath(Path()..moveTo(ship.size * 0.1, ship.size * 0.45)..lineTo(-ship.size * 0.5, ship.size * 1.1)..lineTo(-ship.size * 0.85, ship.size * 0.45)..close(), wingP);
      canvas.drawOval(Rect.fromCenter(center: Offset(-ship.size * 0.85, 0), width: ship.size * 0.3, height: ship.size * 0.35),
          Paint()..color = const Color(0xFF42A5F5));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SpacePainter old) => true;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final List<String> _phrases = ['Think', 'Design', 'Build', 'Develop', 'Deliver'];
  int _phraseIndex = 0;
  String _displayedText = '';
  bool _isDeleting = false;
  bool _showCursor = true;
  bool _isHoveringPhoto = false;
  Timer? _typingTimer, _cursorTimer, _starTimer, _shipTimer;

  final List<_Star> _stars = [];
  final List<_Spaceship> _ships = [];
  final Random _random = Random();

  late AnimationController _fadeController;
  late AnimationController _glowController;
  late Animation<double> _glowAnim;
  late Animation<double> _fadeGreet, _fadeTyping, _fadeDesc, _fadeName,
      _fadeIcons, _fadeBtns, _fadePhoto, _scalePhoto;

  final TextEditingController _emailController = TextEditingController();
  bool _isSending = false;
  String? _sendError;

  final Map<String, bool> _iconHover = {
    'GitHub': false, 'Facebook': false, 'YouTube': false, 'TikTok': false,
  };

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < 150; i++) {
      _stars.add(_Star(
        x: _random.nextDouble(), y: _random.nextDouble(),
        radius: _random.nextDouble() * 1.2 + 0.3,
        twinkleSpeed: _random.nextDouble() * 0.015 + 0.005,
        opacity: _random.nextDouble(), increasing: _random.nextBool(),
      ));
    }
    for (int i = 0; i < 3; i++) _spawnShip();

    _starTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        for (final s in _stars) {
          if (s.increasing) { s.opacity += s.twinkleSpeed; if (s.opacity >= 1.0) { s.opacity = 1.0; s.increasing = false; } }
          else { s.opacity -= s.twinkleSpeed; if (s.opacity <= 0.1) { s.opacity = 0.1; s.increasing = true; } }
        }
      });
    });

    _shipTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted) return;
      setState(() {
        for (int i = _ships.length - 1; i >= 0; i--) {
          _ships[i].x += _ships[i].speedX;
          _ships[i].y += _ships[i].speedY;
          if (_ships[i].x > 1.2 || _ships[i].x < -0.2 || _ships[i].y > 1.2 || _ships[i].y < -0.2) {
            _ships.removeAt(i); _spawnShip();
          }
        }
      });
    });

    // Pulsing glow animation for the glass ring
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));

    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _fadeGreet  = _iv(0.00, 0.25);
    _fadeTyping = _iv(0.15, 0.40);
    _fadeDesc   = _iv(0.32, 0.54);
    _fadeName   = _iv(0.46, 0.65);
    _fadeIcons  = _iv(0.58, 0.76);
    _fadeBtns   = _iv(0.70, 0.90);
    _fadePhoto  = _iv(0.20, 0.65);
    _scalePhoto = Tween<double>(begin: 0.75, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: const Interval(0.20, 0.65, curve: Curves.easeOut)));

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 500), _runTyping);
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() => _showCursor = !_showCursor);
    });
  }

  Animation<double> _iv(double b, double e) => Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Interval(b, e, curve: Curves.easeOut)));

  void _spawnShip() {
    final edge = _random.nextInt(4);
    double x = 0, y = 0, angle = 0, speedX = 0, speedY = 0;
    final speed = _random.nextDouble() * 0.0012 + 0.0004;
    switch (edge) {
      case 0: x = -0.1; y = _random.nextDouble(); angle = _random.nextDouble() * 0.4 - 0.2; speedX = speed; speedY = (_random.nextDouble() - 0.5) * speed * 0.5; break;
      case 1: x = 1.1; y = _random.nextDouble(); angle = pi + _random.nextDouble() * 0.4 - 0.2; speedX = -speed; speedY = (_random.nextDouble() - 0.5) * speed * 0.5; break;
      case 2: x = _random.nextDouble(); y = -0.1; angle = pi / 2 + _random.nextDouble() * 0.4 - 0.2; speedX = (_random.nextDouble() - 0.5) * speed * 0.5; speedY = speed; break;
      default: x = _random.nextDouble(); y = 1.1; angle = -pi / 2 + _random.nextDouble() * 0.4 - 0.2; speedX = (_random.nextDouble() - 0.5) * speed * 0.5; speedY = -speed; break;
    }
    _ships.add(_Spaceship(x: x, y: y, speedX: speedX, speedY: speedY, angle: angle, size: _random.nextDouble() * 6 + 6));
  }

  void _runTyping() {
    final phrase = _phrases[_phraseIndex];
    if (!_isDeleting) {
      if (_displayedText.length < phrase.length) {
        _typingTimer = Timer(const Duration(milliseconds: 110), () {
          if (!mounted) return;
          setState(() => _displayedText = phrase.substring(0, _displayedText.length + 1));
          _runTyping();
        });
      } else {
        _typingTimer = Timer(const Duration(milliseconds: 1500), () {
          if (!mounted) return;
          setState(() => _isDeleting = true);
          _runTyping();
        });
      }
    } else {
      if (_displayedText.isNotEmpty) {
        _typingTimer = Timer(const Duration(milliseconds: 60), () {
          if (!mounted) return;
          setState(() => _displayedText = _displayedText.substring(0, _displayedText.length - 1));
          _runTyping();
        });
      } else {
        setState(() { _isDeleting = false; _phraseIndex = (_phraseIndex + 1) % _phrases.length; });
        _typingTimer = Timer(const Duration(milliseconds: 300), _runTyping);
      }
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _downloadCV() async {
    if (kIsWeb) {
      html.AnchorElement(href: 'assets/images/CV_KP.pdf')
        ..setAttribute('download', 'CV_KP.pdf')
        ..click();
    }
  }

  Future<bool> _sendSupportEmail(String toEmail) async {
    try {
      final r = await http.post(Uri.parse('http://localhost:8000/send-support'),
          headers: {'Content-Type': 'application/json'}, body: jsonEncode({'to': toEmail}));
      return r.statusCode == 200;
    } catch (_) { return false; }
  }

  void _showSupportDialog() {
    _emailController.clear(); _sendError = null; _isSending = false;
    showDialog(
      context: context, barrierColor: Colors.black87,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDS) => Dialog(
        backgroundColor: const Color(0xFF0D0D0D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF299FF1), width: 1.5)),
        child: Padding(padding: const EdgeInsets.all(36), child: SizedBox(width: 420, child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Support Me ☕', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 8),
            Text("Enter your Gmail and we'll send you a thank-you!", style: GoogleFonts.poppins(fontSize: 14, color: Colors.white54)),
            const SizedBox(height: 24),
            TextField(controller: _emailController, keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.poppins(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'your@gmail.com', hintStyle: GoogleFonts.poppins(color: Colors.white30),
                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF299FF1)),
                filled: true, fillColor: const Color(0xFF1A1A1A),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF299FF1), width: 1)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF299FF1), width: 2)),
              )),
            if (_sendError != null) ...[const SizedBox(height: 10), Text(_sendError!, style: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 13))],
            const SizedBox(height: 28),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.white38))),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _isSending ? null : () async {
                  final email = _emailController.text.trim();
                  if (email.isEmpty || !email.contains('@')) { setDS(() => _sendError = 'Please enter a valid email.'); return; }
                  setDS(() => _isSending = true);
                  final ok = await _sendSupportEmail(email);
                  if (ok) {
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      backgroundColor: const Color(0xFF299FF1),
                      content: Text('💙 Support email sent!', style: GoogleFonts.poppins(color: Colors.white))));
                  } else { setDS(() { _isSending = false; _sendError = 'Failed. Is the backend running?'; }); }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF299FF1), foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                child: _isSending
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('Send Support 💙', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              ),
            ]),
          ],
        ))),
      )),
    );
  }

  @override
  void dispose() {
    _typingTimer?.cancel(); _cursorTimer?.cancel(); _starTimer?.cancel(); _shipTimer?.cancel();
    _glowController.dispose(); _fadeController.dispose(); _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: NavBar(activePage: 'Home'),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SpacePainter(_stars, _ships))),
          Center(
            child: SizedBox(
              width: 900,
              child: Row(
                children: [
                  // ── LEFT ──
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeTransition(opacity: _fadeGreet,
                              child: Text('Greetings!', textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w600, color: Colors.white70))),
                          const SizedBox(height: 4),
                          FadeTransition(opacity: _fadeTyping, child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text("I ", style: GoogleFonts.poppins(fontSize: 58, fontWeight: FontWeight.w800, color: Colors.white)),
                              Text(_displayedText, style: GoogleFonts.poppins(fontSize: 58, fontWeight: FontWeight.w800, color: const Color(0xFF299FF1))),
                              AnimatedOpacity(opacity: _showCursor ? 1.0 : 0.0, duration: const Duration(milliseconds: 80),
                                  child: Text('|', style: GoogleFonts.poppins(fontSize: 58, fontWeight: FontWeight.w800, color: const Color(0xFF299FF1)))),
                            ],
                          )),
                          const SizedBox(height: 12),
                          FadeTransition(opacity: _fadeDesc,
                              child: Text('"If they can do it, then I can do it also."', textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white54, fontStyle: FontStyle.italic, height: 1.7))),
                          const SizedBox(height: 18),
                          FadeTransition(opacity: _fadeName,
                              child: Text('Kier Studious', textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: const Color(0xFF299FF1), letterSpacing: 0.5))),
                          const SizedBox(height: 14),
                          FadeTransition(
                            opacity: _fadeIcons,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _glassIcon(icon: Icons.code, url: 'https://github.com/schoolkier01', tooltip: 'GitHub', brandColor: const Color.fromARGB(255, 255, 255, 255)),
                                const SizedBox(width: 10),
                                _glassIcon(icon: Icons.facebook, url: 'https://www.facebook.com/kier.c.pobre', tooltip: 'Facebook', brandColor: const Color.fromARGB(255, 0, 111, 255)),
                                const SizedBox(width: 10),
                                _glassIcon(icon: Icons.play_circle_outline, url: 'https://www.youtube.com/@k14ierzone', tooltip: 'YouTube', brandColor: const Color.fromARGB(255, 255, 0, 0)),
                                const SizedBox(width: 10),
                                _glassIcon(icon: Icons.music_note, url: 'https://www.tiktok.com/@k14ier.zone?is_from_webapp=1&sender_device=pc', tooltip: 'TikTok', brandColor: const Color.fromARGB(255, 66, 65, 65)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          FadeTransition(
                            opacity: _fadeBtns,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _downloadCV,
                                  icon: const Icon(Icons.download_rounded, size: 18),
                                  label: Text('Download CV', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF299FF1), foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                    elevation: 8, shadowColor: const Color(0xFF299FF1).withValues(alpha: 0.5),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                OutlinedButton.icon(
                                  onPressed: _showSupportDialog,
                                  icon: const Icon(Icons.favorite_outline, size: 18, color: Colors.white),
                                  label: Text('Support Me', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Color(0xFF299FF1), width: 2),
                                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── RIGHT: Glassmorphism Circle ──
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: FadeTransition(
                        opacity: _fadePhoto,
                        child: ScaleTransition(
                          scale: _scalePhoto,
                          child: MouseRegion(
                            onEnter: (_) => setState(() => _isHoveringPhoto = true),
                            onExit: (_) => setState(() => _isHoveringPhoto = false),
                            child: AnimatedBuilder(
                              animation: _glowAnim,
                              builder: (context, child) {
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                  width: 420,
                                  height: 420,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    // Pulsing outer glow
                                    boxShadow: _isHoveringPhoto
                                        ? [
                                            BoxShadow(color: const Color(0xFF00CFFF).withValues(alpha: 0.9), blurRadius: 30, spreadRadius: 2),
                                            BoxShadow(color: const Color(0xFF299FF1).withValues(alpha: 0.7), blurRadius: 60, spreadRadius: 10),
                                            BoxShadow(color: const Color(0xFF0055FF).withValues(alpha: 0.5), blurRadius: 100, spreadRadius: 20),
                                            BoxShadow(color: const Color(0xFF001AFF).withValues(alpha: 0.3), blurRadius: 160, spreadRadius: 30),
                                          ]
                                        : [
                                            BoxShadow(color: const Color(0xFF299FF1).withValues(alpha: _glowAnim.value * 0.5), blurRadius: 50, spreadRadius: 4),
                                            BoxShadow(color: const Color(0xFF0D47A1).withValues(alpha: _glowAnim.value * 0.3), blurRadius: 100, spreadRadius: 15),
                                          ],
                                  ),
                                  child: AnimatedScale(
                                    scale: _isHoveringPhoto ? 1.05 : 1.0,
                                    duration: const Duration(milliseconds: 400),
                                    curve: Curves.easeInOut,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [

                                        // ── Glass base circle (frosted blue) ──
                                        Container(
                                          width: 420,
                                          height: 420,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                const Color(0xFF299FF1).withValues(alpha: 0.25),
                                                const Color(0xFF0D47A1).withValues(alpha: 0.15),
                                                const Color(0xFF000820).withValues(alpha: 0.35),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: _isHoveringPhoto
                                                  ? const Color(0xFF00CFFF).withValues(alpha: 0.9)
                                                  : const Color(0xFF299FF1).withValues(alpha: 0.45),
                                              width: _isHoveringPhoto ? 2.5 : 1.5,
                                            ),
                                          ),
                                        ),

                                        // ── Top-left glass shine ──
                                        Positioned(
                                          top: 60,
                                          left: 70,
                                          child: Container(
                                            width: 110,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(40),
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  Colors.white.withValues(alpha: 0.22),
                                                  Colors.white.withValues(alpha: 0.0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),

                                        // ── Bottom-right subtle shine ──
                                        Positioned(
                                          bottom: 70,
                                          right: 65,
                                          child: Container(
                                            width: 60,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(20),
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.white.withValues(alpha: 0.08),
                                                  Colors.white.withValues(alpha: 0.0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),

                                        // ── Profile photo ──
                                        ClipOval(
                                          child: Image.asset(
                                            'assets/images/profile.png',
                                            width: 415,
                                            height: 415,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(Icons.person, size: 160, color: Colors.white),
                                          ),
                                        ),

                                        // ── Frosted glass overlay on top (subtle) ──
                                        Container(
                                          width: 390,
                                          height: 390,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.white.withValues(alpha: 0.07),
                                                Colors.transparent,
                                                const Color(0xFF0D47A1).withValues(alpha: 0.08),
                                              ],
                                              stops: const [0.0, 0.5, 1.0],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassIcon({required IconData icon, required String url, required String tooltip, required Color brandColor}) {
    final isHovered = _iconHover[tooltip] ?? false;
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _iconHover[tooltip] = true),
        onExit: (_) => setState(() => _iconHover[tooltip] = false),
        child: GestureDetector(
          onTap: () => _launchURL(url),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: 50, height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: isHovered
                    ? [brandColor.withValues(alpha: 0.6), brandColor.withValues(alpha: 0.25)]
                    : [const Color(0xFF299FF1).withValues(alpha: 0.25), const Color(0xFF0D47A1).withValues(alpha: 0.15)],
              ),
              border: Border.all(
                color: isHovered ? brandColor.withValues(alpha: 0.85) : const Color(0xFF299FF1).withValues(alpha: 0.5),
                width: 1.2,
              ),
              boxShadow: isHovered
                  ? [BoxShadow(color: brandColor.withValues(alpha: 0.5), blurRadius: 16, spreadRadius: 1)]
                  : [BoxShadow(color: const Color(0xFF299FF1).withValues(alpha: 0.2), blurRadius: 8)],
            ),
            child: Icon(icon, color: isHovered ? Colors.white : const Color(0xFF7DD8FF), size: 21),
          ),
        ),
      ),
    );
  }
}