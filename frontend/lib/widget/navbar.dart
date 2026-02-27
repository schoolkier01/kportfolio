import 'package:flutter/material.dart';

class NavBar extends StatefulWidget implements PreferredSizeWidget {
  final String activePage;

  const NavBar({super.key, required this.activePage});

  @override
  Size get preferredSize => const Size.fromHeight(90); // ← taller navbar

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000), // ← much slower shimmer
    )..repeat();

    _shimmerAnim = Tween<double>(begin: -1.5, end: 2.5).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navItems = ['Home', 'About', 'Project'];

    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      toolbarHeight: 90, // ← match preferredSize height
      titleSpacing: 60,
      title: AnimatedBuilder(
        animation: _shimmerAnim,
        builder: (context, child) {
          return ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: const [
                  Colors.white,
                  Color(0xFF299FF1),
                  Color(0xFF7DD8FF),
                  Color(0xFF299FF1),
                  Colors.white,
                ],
                stops: [
                  (_shimmerAnim.value - 0.4).clamp(0.0, 1.0),
                  (_shimmerAnim.value - 0.15).clamp(0.0, 1.0),
                  _shimmerAnim.value.clamp(0.0, 1.0),
                  (_shimmerAnim.value + 0.15).clamp(0.0, 1.0),
                  (_shimmerAnim.value + 0.4).clamp(0.0, 1.0),
                ],
              ).createShader(bounds);
            },
            child: const Text(
              'Kier Studious',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          );
        },
      ),
      actions: [
        ...navItems.map((item) {
          final isActive = item == widget.activePage;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkWell(
              onTap: () {
                if (!isActive) {
                  final routes = {
                    'Home': '/',
                    'About': '/about',
                    'Project': '/project',
                  };
                  Navigator.of(context)
                      .pushReplacementNamed(routes[item]!);
                }
              },
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive ? Colors.white : Colors.grey,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 2,
                    width: isActive ? 30 : 0,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        // Contact pill button
        Padding(
          padding: const EdgeInsets.only(right: 60, left: 16),
          child: ElevatedButton(
            onPressed: () {
              if (widget.activePage != 'Contact') {
                Navigator.of(context).pushReplacementNamed('/contact');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF299FF1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              elevation: 6,
              shadowColor: const Color(0xFF299FF1).withValues(alpha: 0.5),
            ),
            child: const Text(
              'Contact',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}