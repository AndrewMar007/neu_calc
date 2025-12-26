import 'package:flutter/material.dart';

class NeumorphWrapper extends StatelessWidget {
  final double height;
  final double width;
  final Widget child;
  const NeumorphWrapper({
    super.key,
    required this.height,
    required this.width,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.circular(30.0),
        child: Stack(
          alignment: AlignmentGeometry.center,
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30.0),
                  boxShadow: [
                    BoxShadow(
                      offset: Offset(-10, -10),
                      blurRadius: 20.0,
                      color: const Color.fromARGB(255, 78, 78, 78),
                      spreadRadius: -2,
                    ),
                    BoxShadow(
                      offset: Offset(3, 3),
                      blurRadius: 5.0,
                      color: const Color.fromARGB(255, 209, 223, 255),
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
        
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30.0),
                  boxShadow: [
                    BoxShadow(
                      offset: Offset(10, 10),
                      blurRadius: 2.0,
                      color: const Color.fromARGB(255, 255, 255, 255),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      offset: Offset(1, 1),
                      blurRadius: 3.0,
                      color: const Color.fromARGB(255, 209, 223, 255),
                      spreadRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
        
            Center(
              child: Container(
                height: height,
                width: width,
               // color: Color.fromARGB(255, 211, 224, 255),
        
                child: Center(child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
