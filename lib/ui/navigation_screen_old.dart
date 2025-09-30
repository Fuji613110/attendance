import 'dart:async';
import 'package:attendance/webview_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  String currentDate = "";
  String currentTime = "";
  bool localeReady = false; // tunggu locale siap

  @override
  void initState() {
    super.initState();
    _initDateTime();
  }

  Future<void> _initDateTime() async {
    // beri jeda agar intl locale siap
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() {
      localeReady = true;
    });

    _updateDateTime();
    Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateDateTime();
    });
  }

  void _updateDateTime() {
    if (!localeReady) return;
    setState(() {
      currentDate = DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(DateTime.now());
      currentTime = DateFormat("HH:mm:ss").format(DateTime.now());
    });
  }

  Widget _buildAvatar(String imagePath) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.orange, // lingkaran belakang
      ),
      child: ClipOval(
        child: Image.asset(
          imagePath,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  int _selectedIndex = 0;

  void _onNavTap(int index) {
    if (index == 0) {
      // WebView Google
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WebViewScreen()),
      );
    } else if (index == 1) {
      // Logout ke Login
      Navigator.pushReplacementNamed(context, "/login");
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            "assets/background/bg-potrait-3.jpg",
            fit: BoxFit.cover,
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.black.withOpacity(0.3),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),

          // Content
          Column(
            children: [
              // Custom AppBar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 40, 16, 20),
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    // Nama & jabatan
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          SizedBox(height: 20),
                          Text(
                            "Fulan Bin Fulan",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Software Engineer",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Foto profil dengan lingkaran
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          "assets/avatar/avatar_man.png",
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Body rata tengah
              Expanded(
                child: localeReady
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Hari, tanggal
                    Text(
                      currentDate,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Jam real-time
                    Text(
                      currentTime,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Tombol Absen Bulat
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(60),
                        backgroundColor: Colors.orange,
                        elevation: 6,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.camera_alt_rounded,
                              size: 80, color: Colors.white),
                          SizedBox(height: 8),
                          Text(
                            "Masuk",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Jam Masuk & Keluar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // Jam Masuk
                          Column(
                            children: [
                              const Text(
                                "Jam Masuk",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildAvatar("assets/avatar/avatar_man.png"),
                              const SizedBox(height: 8),
                              const Text(
                                "--:--",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),

                          // Jam Keluar
                          Column(
                            children: [
                              const Text(
                                "Jam Keluar",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildAvatar("assets/avatar/avatar_man.png"),
                              const SizedBox(height: 8),
                              const Text(
                                "--:--",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    : const Center(
                  child: CircularProgressIndicator(
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // 🔽 Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.orange,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.public),
            label: "Google",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: "Logout",
          ),
        ],
      ),
    );
  }
}
