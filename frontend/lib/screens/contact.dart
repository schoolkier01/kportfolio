import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' hide Path;
import '../widget/navbar.dart';
import 'dart:ui';

// ── Space background ──────────────────────────────────────────────────────────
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
    for (final s in stars) {
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.radius * 2.5,
          Paint()
            ..color = Colors.white.withOpacity(s.opacity * 0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.radius,
          Paint()..color = Colors.white.withOpacity(s.opacity));
    }
    for (final ship in ships) {
      canvas.save();
      canvas.translate(ship.x * size.width, ship.y * size.height);
      canvas.rotate(ship.angle);
      canvas.drawPath(
          Path()
            ..moveTo(-ship.size * 2.5, -ship.size * 0.25)
            ..lineTo(-ship.size * 0.6, 0)
            ..lineTo(-ship.size * 2.5, ship.size * 0.25)
            ..close(),
          Paint()
            ..shader = LinearGradient(colors: [
              const Color(0xFF00CFFF).withOpacity(0.0),
              const Color(0xFF299FF1).withOpacity(0.6)
            ]).createShader(Rect.fromLTWH(-ship.size * 2.5, -ship.size * 0.3, ship.size * 2.5, ship.size * 0.6)));
      canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: ship.size * 2.2, height: ship.size * 0.8),
          Paint()
            ..color = const Color(0xFF299FF1).withOpacity(0.25)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, ship.size));
      canvas.drawPath(
          Path()
            ..moveTo(ship.size * 1.1, 0)
            ..lineTo(-ship.size * 0.6, -ship.size * 0.45)
            ..lineTo(-ship.size * 0.9, 0)
            ..lineTo(-ship.size * 0.6, ship.size * 0.45)
            ..close(),
          Paint()..color = const Color(0xFFD0EEFF));
      canvas.drawOval(
          Rect.fromCenter(center: Offset(ship.size * 0.1, 0), width: ship.size * 0.7, height: ship.size * 0.4),
          Paint()..color = const Color(0xFF80D8FF).withOpacity(0.9));
      final wp = Paint()..color = const Color(0xFF90CAF9);
      canvas.drawPath(
          Path()
            ..moveTo(ship.size * 0.1, -ship.size * 0.45)
            ..lineTo(-ship.size * 0.5, -ship.size * 1.1)
            ..lineTo(-ship.size * 0.85, -ship.size * 0.45)
            ..close(),
          wp);
      canvas.drawPath(
          Path()
            ..moveTo(ship.size * 0.1, ship.size * 0.45)
            ..lineTo(-ship.size * 0.5, ship.size * 1.1)
            ..lineTo(-ship.size * 0.85, ship.size * 0.45)
            ..close(),
          wp);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(-ship.size * 0.85, 0), width: ship.size * 0.3, height: ship.size * 0.35),
          Paint()..color = const Color(0xFF42A5F5));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SpacePainter old) => true;
}

// ── Data ──────────────────────────────────────────────────────────────────────
class _PinData {
  final String label, detail;
  final LatLng pos;
  final bool isMain;
  const _PinData({required this.label, required this.detail, required this.pos, this.isMain = false});
}

class _CountryData {
  final String name;
  final LatLng center;
  final double zoom;
  final Color color;
  final List<_PinData> pins;
  const _CountryData({required this.name, required this.center, required this.zoom,
      required this.color, required this.pins});
}

const _countries = [
  _CountryData(
    name: 'Philippines',
    center: LatLng(12.5, 122.0),
    zoom: 5.5,
    color: Color(0xFF00C6FF),
    pins: [
      _PinData(label: 'Isabela', detail: 'Cagayan Valley, Luzon', pos: LatLng(16.97, 121.81)),
      _PinData(label: 'Manila', detail: 'National Capital Region', pos: LatLng(14.60, 120.98), isMain: true),
      _PinData(label: 'Escalante', detail: 'Negros Occidental, Visayas', pos: LatLng(10.83, 123.50)),
    ],
  ),
  _CountryData(
    name: 'Hong Kong',
    center: LatLng(22.30, 113.95),
    zoom: 10.5,
    color: Color(0xFF40E0D0),
    pins: [
      _PinData(label: 'HKIA', detail: 'Hong Kong Intl Airport, Lantau Island', pos: LatLng(22.308, 113.915)),
    ],
  ),
  _CountryData(
    name: 'Australia',
    center: LatLng(-27.8, 153.2),
    zoom: 7.5,
    color: Color(0xFF4FC3F7),
    pins: [
      _PinData(label: 'Brisbane', detail: 'Queensland, Australia', pos: LatLng(-27.47, 153.03)),
      _PinData(label: 'Gold Coast', detail: 'Queensland, Australia', pos: LatLng(-28.02, 153.43)),
    ],
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> with TickerProviderStateMixin {
  final List<_Star> _stars = [];
  final List<_Spaceship> _ships = [];
  final Random _rng = Random();
  Timer? _starTimer, _shipTimer;

  int _activeCountry = 0;
  _PinData? _selectedPin;
  late MapController _mapController;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  late AnimationController _switchController;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _sending = false;

  // ── Point this to your actual backend URL ──
  static const String _backendUrl = 'http://localhost:8000/api/send-email';

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    for (int i = 0; i < 130; i++) {
      _stars.add(_Star(
          x: _rng.nextDouble(), y: _rng.nextDouble(),
          radius: _rng.nextDouble() * 1.1 + 0.3,
          twinkleSpeed: _rng.nextDouble() * 0.015 + 0.005,
          opacity: _rng.nextDouble(),
          increasing: _rng.nextBool()));
    }
    for (int i = 0; i < 3; i++) _spawnShip();

    _starTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        for (final s in _stars) {
          if (s.increasing) {
            s.opacity += s.twinkleSpeed;
            if (s.opacity >= 1.0) { s.opacity = 1.0; s.increasing = false; }
          } else {
            s.opacity -= s.twinkleSpeed;
            if (s.opacity <= 0.1) { s.opacity = 0.1; s.increasing = true; }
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
          if (_ships[i].x > 1.2 || _ships[i].x < -0.2 || _ships[i].y > 1.2 || _ships[i].y < -0.2) {
            _ships.removeAt(i);
            _spawnShip();
          }
        }
      });
    });

    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _switchController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _switchController.value = 1.0;
  }

  void _spawnShip() {
    final e = _rng.nextInt(4);
    double x = 0, y = 0, angle = 0, sx = 0, sy = 0;
    final sp = _rng.nextDouble() * 0.0012 + 0.0004;
    switch (e) {
      case 0: x = -0.1; y = _rng.nextDouble(); angle = _rng.nextDouble() * 0.4 - 0.2; sx = sp; sy = (_rng.nextDouble() - 0.5) * sp * 0.5; break;
      case 1: x = 1.1;  y = _rng.nextDouble(); angle = pi + _rng.nextDouble() * 0.4 - 0.2; sx = -sp; sy = (_rng.nextDouble() - 0.5) * sp * 0.5; break;
      case 2: x = _rng.nextDouble(); y = -0.1; angle = pi / 2 + _rng.nextDouble() * 0.4 - 0.2; sx = (_rng.nextDouble() - 0.5) * sp * 0.5; sy = sp; break;
      default: x = _rng.nextDouble(); y = 1.1; angle = -pi / 2 + _rng.nextDouble() * 0.4 - 0.2; sx = (_rng.nextDouble() - 0.5) * sp * 0.5; sy = -sp; break;
    }
    _ships.add(_Spaceship(x: x, y: y, speedX: sx, speedY: sy, angle: angle, size: _rng.nextDouble() * 6 + 6));
  }

  @override
  void dispose() {
    _starTimer?.cancel();
    _shipTimer?.cancel();
    _pulseController.dispose();
    _switchController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _switchCountry(int idx) {
    if (idx == _activeCountry) return;
    _switchController.forward(from: 0).then((_) {
      setState(() { _activeCountry = idx; _selectedPin = null; });
      final c = _countries[idx];
      _mapController.move(c.center, c.zoom);
    });
  }

  void _tapPin(_PinData pin) {
    setState(() => _selectedPin = pin);
    _mapController.move(pin.pos, _countries[_activeCountry].zoom + 1);
    if (pin.isMain) _showManilaPopup(pin);
  }

  void _showManilaPopup(_PinData pin) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              width: 340,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [
                    Colors.red.withOpacity(0.20),
                    const Color(0xFF1a0000).withOpacity(0.85),
                    Colors.black.withOpacity(0.80),
                  ],
                ),
                border: Border.all(color: Colors.red.withOpacity(0.50), width: 1.2),
                boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.25), blurRadius: 30, spreadRadius: 2)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    _PulsingDot(color: Colors.red),
                    const SizedBox(width: 10),
                    const Text('MAIN LOCATION',
                        style: TextStyle(color: Colors.redAccent, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.of(ctx).pop(),
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08), border: Border.all(color: Colors.white.withOpacity(0.15))),
                        child: const Icon(Icons.close, color: Colors.white54, size: 14),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    const Text('Manila', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    const SizedBox(width: 8),
                    const Padding(padding: EdgeInsets.only(bottom: 5), child: Text('🇵🇭', style: TextStyle(fontSize: 18))),
                  ]),
                  const SizedBox(height: 4),
                  Text(pin.detail, style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13)),
                  const SizedBox(height: 20),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _infoChip(Icons.location_on_rounded, '14.5995° N, 120.9842° E'),
                    _infoChip(Icons.home_rounded, 'Home Base'),
                    _infoChip(Icons.access_time_rounded, 'UTC +8'),
                  ]),
                  const SizedBox(height: 22),
                  Divider(color: Colors.red.withOpacity(0.25), thickness: 1),
                  const SizedBox(height: 16),
                  Text(
                    'This is where I\'m currently based. Feel free to reach out. I\'m always open to new opportunities and collaborations! 🚀',
                    style: TextStyle(color: Colors.white.withOpacity(0.70), fontSize: 13, height: 1.6),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.80),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text('Got it!', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.red.withOpacity(0.30), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.redAccent, size: 13),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    );
  }

  // ── Send via backend API ──────────────────────────────────────────────────
  Future<void> _sendMessage() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final message = _messageCtrl.text.trim();

    if (name.isEmpty || email.isEmpty || message.isEmpty) {
      _showSnack('Please fill all fields.', isError: true);
      return;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      _showSnack('Please enter a valid email address.', isError: true);
      return;
    }

    setState(() => _sending = true);

    try {
      final response = await http.post(
        Uri.parse(_backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'message': message}),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        _nameCtrl.clear();
        _emailCtrl.clear();
        _messageCtrl.clear();
        _showSnack('Message sent! I\'ll get back to you within 24 hours. 💙');
      } else {
        final body = jsonDecode(response.body);
        _showSnack(body['error'] ?? 'Something went wrong. Please try again.', isError: true);
      }
    } on TimeoutException {
      _showSnack('Request timed out. Please try again.', isError: true);
    } catch (_) {
      _showSnack('Could not reach server. Please try again later.', isError: true);
    }

    setState(() => _sending = false);
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF00C6FF),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      content: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final country = _countries[_activeCountry];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: NavBar(activePage: 'Contact'),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SpacePainter(_stars, _ships))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── LEFT: Map ──────────────────────────────────────────────
                Expanded(
                  flex: 55,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('WHERE I\'VE BEEN',
                          style: TextStyle(color: country.color.withOpacity(0.75), fontSize: 10, letterSpacing: 4, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      const Text('Across Asia-Pacific',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              FlutterMap(
                                mapController: _mapController,
                                options: MapOptions(
                                  initialCenter: country.center,
                                  initialZoom: country.zoom,
                                  interactionOptions: const InteractionOptions(
                                    flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                                  ),
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate: 'https://cartodb-basemaps-{s}.global.ssl.fastly.net/dark_all/{z}/{x}/{y}.png',
                                    subdomains: const ['a', 'b', 'c', 'd'],
                                    userAgentPackageName: 'com.kierstudious.app',
                                  ),
                                  MarkerLayer(
                                    markers: country.pins.map((pin) {
                                      final isSel = _selectedPin == pin;
                                      final pinColor = pin.isMain ? Colors.red : country.color;
                                      return Marker(
                                        point: pin.pos,
                                        width: 40, height: 40,
                                        child: GestureDetector(
                                          onTap: () => _tapPin(pin),
                                          child: AnimatedBuilder(
                                            animation: _pulseAnim,
                                            builder: (_, __) {
                                              final p = _pulseAnim.value;
                                              return Stack(alignment: Alignment.center, children: [
                                                Container(
                                                  width: 10 + p * (isSel ? 24 : 14),
                                                  height: 10 + p * (isSel ? 24 : 14),
                                                  decoration: BoxDecoration(shape: BoxShape.circle,
                                                      color: pinColor.withOpacity((1 - p) * (isSel ? 0.40 : 0.22))),
                                                ),
                                                Container(
                                                  width: isSel ? 15 : 10, height: isSel ? 15 : 10,
                                                  decoration: BoxDecoration(shape: BoxShape.circle,
                                                      color: pinColor.withOpacity(0.25),
                                                      border: Border.all(color: pinColor.withOpacity(0.9), width: 1.5)),
                                                ),
                                                Container(
                                                  width: isSel ? 8 : 5, height: isSel ? 8 : 5,
                                                  decoration: BoxDecoration(shape: BoxShape.circle, color: pinColor,
                                                      boxShadow: [BoxShadow(color: pinColor.withOpacity(0.9), blurRadius: 8, spreadRadius: 1)]),
                                                ),
                                                if (pin.isMain)
                                                  Positioned(
                                                    top: 0,
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6),
                                                          boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.6), blurRadius: 6)]),
                                                      child: const Text('HOME', style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                                                    ),
                                                  ),
                                              ]);
                                            },
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                              IgnorePointer(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                                      colors: [country.color.withOpacity(0.05), Colors.transparent, const Color(0xFF003EA0).withOpacity(0.08)],
                                    ),
                                  ),
                                ),
                              ),
                              if (_selectedPin != null)
                                Positioned(
                                  left: 12, bottom: 56,
                                  child: _pinCard(_selectedPin!, _selectedPin!.isMain ? Colors.red : country.color),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(_countries.length, (i) {
                          final c = _countries[i];
                          final isActive = i == _activeCountry;
                          return GestureDetector(
                            onTap: () => _switchCountry(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: isActive ? c.color.withOpacity(0.20) : Colors.white.withOpacity(0.05),
                                border: Border.all(color: isActive ? c.color.withOpacity(0.70) : Colors.white.withOpacity(0.15), width: 1.2),
                                boxShadow: isActive ? [BoxShadow(color: c.color.withOpacity(0.20), blurRadius: 12)] : [],
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: isActive ? c.color : Colors.white38)),
                                const SizedBox(width: 8),
                                Text(c.name, style: TextStyle(color: isActive ? Colors.white : Colors.white54, fontSize: 12, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
                              ]),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

                // ── RIGHT: Contact form ─────────────────────────────────────
                Expanded(
                  flex: 45,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF00C6FF).withOpacity(0.10),
                              const Color(0xFF003EA0).withOpacity(0.14),
                              Colors.black.withOpacity(0.55),
                            ],
                          ),
                          border: Border.all(color: Colors.white.withOpacity(0.10), width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(width: 3, height: 18, decoration: BoxDecoration(color: const Color(0xFF00C6FF), borderRadius: BorderRadius.circular(2))),
                              const SizedBox(width: 10),
                              Text('GET IN TOUCH', style: TextStyle(color: const Color(0xFF00C6FF).withOpacity(0.80), fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.w600)),
                            ]),
                            const SizedBox(height: 10),
                            const Text('Send a Message', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.check_circle, color: Color(0xFF00C6FF), size: 14),
                              const SizedBox(width: 6),
                              Text('Guaranteed response within 24 hours', style: TextStyle(color: Colors.white.withOpacity(0.50), fontSize: 12)),
                            ]),
                            const SizedBox(height: 24),

                            // ── Fixed form fields with aligned icons + hover ──
                            _HoverFormField(controller: _nameCtrl, hint: 'Your Name', icon: Icons.person_outline),
                            const SizedBox(height: 12),
                            _HoverFormField(controller: _emailCtrl, hint: 'Email Address', icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
                            const SizedBox(height: 12),
                            _HoverFormField(controller: _messageCtrl, hint: 'Message', icon: Icons.chat_bubble_outline, maxLines: 4),
                            const SizedBox(height: 20),

                            _HoverSendButton(sending: _sending, onTap: _sendMessage),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pinCard(_PinData pin, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [color.withOpacity(0.20), Colors.black.withOpacity(0.70)]),
            border: Border.all(color: color.withOpacity(0.45), width: 1),
            boxShadow: [BoxShadow(color: color.withOpacity(0.20), blurRadius: 20, spreadRadius: 2)],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color,
                boxShadow: [BoxShadow(color: color.withOpacity(0.8), blurRadius: 5)])),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Text(pin.label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                if (pin.isMain) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                    child: const Text('HOME', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
                  ),
                ],
              ]),
              Text(pin.detail, style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 11)),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ── Hover-animated form field ─────────────────────────────────────────────────
class _HoverFormField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType keyboardType;

  const _HoverFormField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<_HoverFormField> createState() => _HoverFormFieldState();
}

class _HoverFormFieldState extends State<_HoverFormField> with SingleTickerProviderStateMixin {
  bool _hovered = false;
  bool _focused = false;
  final FocusNode _focusNode = FocusNode();
  late AnimationController _animCtrl;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _glowAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _focusNode.addListener(() {
      setState(() => _focused = _focusNode.hasFocus);
      _focused ? _animCtrl.forward() : _animCtrl.reverse();
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _hovered || _focused;
    final isMultiline = widget.maxLines > 1;

    return MouseRegion(
      onEnter: (_) => setState(() {
        _hovered = true;
        if (!_focused) _animCtrl.forward();
      }),
      onExit: (_) => setState(() {
        _hovered = false;
        if (!_focused) _animCtrl.reverse();
      }),
      child: AnimatedBuilder(
        animation: _glowAnim,
        builder: (_, __) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isActive
                ? const Color(0xFF00C6FF).withOpacity(0.07)
                : Colors.white.withOpacity(0.05),
            border: Border.all(
              color: isActive
                  ? const Color(0xFF00C6FF).withOpacity(0.55)
                  : Colors.white.withOpacity(0.10),
              width: 1.2,
            ),
            boxShadow: isActive
                ? [BoxShadow(
                    color: const Color(0xFF00C6FF).withOpacity(0.12 * _glowAnim.value),
                    blurRadius: 14,
                    spreadRadius: 1,
                  )]
                : [],
          ),
          // Use IntrinsicHeight so icon aligns properly in single-line rows
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 14,
                    top: isMultiline ? 15 : 0,
                    right: 0,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      widget.icon,
                      key: ValueKey(isActive),
                      color: isActive
                          ? const Color(0xFF00C6FF).withOpacity(0.90)
                          : Colors.white.withOpacity(0.35),
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    maxLines: widget.maxLines,
                    keyboardType: widget.keyboardType,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.30), fontSize: 13),
                      border: InputBorder.none,
                      // Uniform vertical padding — keeps hint text at top, icon aligns naturally
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 0),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Hover-animated send button ────────────────────────────────────────────────
class _HoverSendButton extends StatefulWidget {
  final bool sending;
  final VoidCallback onTap;
  const _HoverSendButton({required this.sending, required this.onTap});

  @override
  State<_HoverSendButton> createState() => _HoverSendButtonState();
}

class _HoverSendButtonState extends State<_HoverSendButton> with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.025)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.sending ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) { setState(() => _hovered = true); _ctrl.forward(); },
      onExit: (_) { setState(() => _hovered = false); _ctrl.reverse(); },
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: _hovered && !widget.sending
                  ? [const Color(0xFF33D6FF), const Color(0xFF0099CC)]
                  : [const Color(0xFF00C6FF), const Color(0xFF0099EE)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00C6FF).withOpacity(_hovered ? 0.50 : 0.25),
                blurRadius: _hovered ? 22 : 10,
                spreadRadius: _hovered ? 1 : 0,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.sending ? null : widget.onTap,
              borderRadius: BorderRadius.circular(12),
              splashColor: Colors.white.withOpacity(0.15),
              highlightColor: Colors.white.withOpacity(0.05),
              child: Center(
                child: widget.sending
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        AnimatedSlide(
                          duration: const Duration(milliseconds: 200),
                          offset: _hovered ? const Offset(0.2, 0) : Offset.zero,
                          child: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 8),
                        const Text('Send Message',
                            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                      ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Pulsing dot ───────────────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 9, height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withOpacity(_anim.value),
          boxShadow: [BoxShadow(color: widget.color.withOpacity(_anim.value * 0.8), blurRadius: 6, spreadRadius: 1)],
        ),
      ),
    );
  }
}