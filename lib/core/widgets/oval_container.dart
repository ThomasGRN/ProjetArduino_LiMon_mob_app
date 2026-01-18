import 'package:flutter/material.dart';
import 'package:projet_arduino/core/constants/app_colors.dart';

class OvalContainer extends StatelessWidget {
  final int peopleNbr;

  const OvalContainer({super.key, required this.peopleNbr});

  @override
  Widget build(BuildContext context) {
    final double width = double.infinity;
    final double height = 50;

    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(height),

        border: Border.all(color: AppColors.black, width: 3),

        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.lightYellow, AppColors.darkYellow],
        ),
      ),

      child: Text(
        peopleNbr.toString(),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
    );
  }
}
