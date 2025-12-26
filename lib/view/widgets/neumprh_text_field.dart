import 'package:flutter/material.dart';
import 'package:flutter_application_2/view/widgets/neumoprh_button.dart';
import 'package:flutter_application_2/view/widgets/neumorph_wrapper.dart';

class NeumorphTextField extends StatefulWidget {
  final double height;
  final double width;
  final String text;
  const NeumorphTextField({
    super.key,
    required this.height,
    required this.width,
    required this.text,
  });

  @override
  State<NeumorphTextField> createState() =>
      __NeumorphTextFieldStateState();
}

class __NeumorphTextFieldStateState extends State<NeumorphTextField> {
  @override
  Widget build(BuildContext context) {
    return NeumorphWrapper(
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 20.0, vertical: 5.0),
        child: TextField(
           decoration: InputDecoration(
                border: InputBorder.none,
                hintText: widget.text,
                hintStyle: const TextStyle(color: Colors.black, fontSize: 24)),
        ),
      ),
      height: widget.height,
      width: widget.width ,
    );
  }
}
