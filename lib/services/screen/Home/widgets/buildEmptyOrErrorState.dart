  import 'package:flutter/material.dart';

Widget buildEmptyOrErrorState({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 32,
        ),

        child: 
        Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Container(
              padding:
                  const EdgeInsets.all(20),

              decoration:
                  BoxDecoration(
                color:
                    iconColor.withOpacity(
                  0.1,
                ),
                shape:
                    BoxShape.circle,
              ),

              child: Icon(
                icon,
                size: 48,
                color: iconColor,
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            Text(
              title,

              style:
                  const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
                color:
                    Color(0xFF0F172A),
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              message,

              textAlign:
                  TextAlign.center,

              style:
                  TextStyle(
                fontSize: 14,
                color:
                    Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
