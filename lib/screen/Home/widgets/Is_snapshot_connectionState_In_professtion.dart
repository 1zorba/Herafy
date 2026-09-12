
import 'package:chatApp/screen/Home/constance/colors.dart';
import 'package:flutter/material.dart';

Widget  Is_snapshot_connectionState(){
  return  Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: primaryColor,
                    strokeWidth: 3,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'جاري تحميل البيانات...',
                    style: TextStyle(
                      color:
                          Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              );
}
   