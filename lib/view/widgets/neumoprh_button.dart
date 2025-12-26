import 'package:flutter/material.dart';

class NeumoprhButton extends StatefulWidget {
  final Widget widget;
  final Color backgroundColor;
  final VoidCallback onPressed;
  final double height;
  final double width;
  const NeumoprhButton({
    super.key,
    required this.widget,
    required this.backgroundColor,
    required this.height,
    required this.width,
    required this.onPressed,
  });

  @override
  State<NeumoprhButton> createState() => _NeumoprhButtonState();
}

class _NeumoprhButtonState extends State<NeumoprhButton> {
  bool _isPressed = false;
  final Color _bgColor = const Color.fromARGB(255, 209, 223, 255);
  final double _borderRadius = 100.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        height: widget.height,
        width: widget.width,
        duration: const Duration(milliseconds: 50),
        //padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(_borderRadius),
          boxShadow: _isPressed ? _pressedShadow1() : _elevatedShadow1(),
        ),
        child: ClipRRect(
          borderRadius: BorderRadiusGeometry.circular(_borderRadius),
          child: Stack(
            alignment: AlignmentGeometry.center,
            children: [
              _isPressed
                  ? Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_borderRadius),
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
                    )
                  : SizedBox(),
              _isPressed
                  ? Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_borderRadius),
                          boxShadow: _pressedShadow2(),
                        ),
                      ),
                    )
                  : SizedBox(),

              Center(
                child: Container(
                  height: _isPressed ? widget.height * 0.93 : widget.height,
                  width: _isPressed ? widget.width * 0.93 : widget.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_borderRadius),
                    color: _isPressed
                        ? Colors.transparent
                        : Color.fromARGB(255, 211, 224, 255),
                  ),
                  child: Center(child: widget.widget),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<BoxShadow> _elevatedShadow1() {
  return [
    BoxShadow(
      offset: Offset(-1, -1),
      blurRadius: 2.0,
      color: const Color.fromARGB(255, 252, 252, 255),
      spreadRadius: 0,
    ),
    BoxShadow(
      offset: Offset(1, 1),
      blurRadius: 1.0,
      color: const Color.fromARGB(237, 160, 160, 167),
      spreadRadius: 0,
    ),
  ];
}

List<BoxShadow> _elevatedShadow2() {
  return [
    BoxShadow(
      offset: Offset(3, 3),
      blurRadius: 5.0,
      color: const Color.fromARGB(255, 255, 255, 255),
      spreadRadius: 0,
    ),
  ];
}

List<BoxShadow> _pressedShadow1() {
  return [
    BoxShadow(
      offset: Offset(3, 3),
      blurRadius: 5.0,
      color: const Color.fromARGB(255, 209, 223, 255),
      spreadRadius: 1,
    ),
    BoxShadow(
      offset: Offset(-3, -3),
      blurRadius: 5.0,
      color: const Color.fromARGB(255, 209, 223, 255),
      spreadRadius: 1,
    ),
  ];
}

List<BoxShadow> _pressedShadow2() {
  return [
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
  ];
}

List<BoxShadow> _pressedShadow3() {
  return [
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
  ];
}
