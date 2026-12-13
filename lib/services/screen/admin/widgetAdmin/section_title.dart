import 'package:flutter/material.dart';

class section_title extends StatelessWidget {
  section_title(this.title);
 final String title;
  @override
  Widget build(BuildContext context) {
       return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 7),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFA1A1AA),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
