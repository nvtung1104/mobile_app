import 'package:flutter/material.dart';
import 'main_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple[100]!,
              Colors.blue[100]!,
              Colors.pink[50]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: isLandscape ? size.height * 0.05 : size.height * 0.1),
                  
                  // Decorative elements
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: isLandscape ? size.width * 0.6 : size.width * 0.85,
                        height: isLandscape ? size.height * 0.5 : size.height * 0.22,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.yellow, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isLandscape ? 20 : 15,
                            ),
                            child: FittedBox( // ✅ FIX: Dùng FittedBox để tự động scale
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min, // ✅ FIX: Không chiếm hết không gian
                                children: [
                                  Text(
                                    '✨',
                                    style: TextStyle(fontSize: isLandscape ? 35 : 32),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Math',
                                    style: TextStyle(
                                      fontSize: isLandscape ? size.height * 0.15 : size.width * 0.13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Kid',
                                    style: TextStyle(
                                      fontSize: isLandscape ? size.height * 0.15 : size.width * 0.13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.pink[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Only show ice cream icon
                      if (!isLandscape)
                        Positioned(
                          right: -15,
                          bottom: -15,
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.yellow[600],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '🍦',
                              style: TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                      if (isLandscape)
                        Positioned(
                          right: 20,
                          bottom: 20,
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.yellow[600],
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Text(
                              '🍦',
                              style: TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                    ],
                  ),
                  
                  SizedBox(height: isLandscape ? size.height * 0.05 : size.height * 0.05),
                  
                  // Subtitle
                  Text(
                    'MATH PROGRAM FOR AGES 3-8',
                    style: TextStyle(
                      fontSize: isLandscape ? size.height * 0.04 : size.width * 0.04,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                      letterSpacing: 1.2,
                    ),
                  ),
                  
                  SizedBox(height: isLandscape ? size.height * 0.08 : size.height * 0.08),
                  
                  // Start button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: isLandscape ? size.width * 0.4 : size.width * 0.7,
                      padding: EdgeInsets.symmetric(
                        vertical: isLandscape ? 15 : 20,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.yellow[600]!, Colors.orange[400]!],
                        ),
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'START!',
                          style: TextStyle(
                            fontSize: isLandscape ? 24 : 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: isLandscape ? size.height * 0.05 : size.height * 0.1),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
