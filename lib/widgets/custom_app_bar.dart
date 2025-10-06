import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CustomAppBar extends StatelessWidget {
  final VoidCallback onStatsPressed;
  final VoidCallback onSettingsPressed;

  const CustomAppBar({
    Key? key,
    required this.onStatsPressed,
    required this.onSettingsPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          'My Tasks',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color ?? AppColors.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryColor.withOpacity(0.1),
                AppColors.backgroundColor,
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: onStatsPressed,
          icon: Icon(Icons.bar_chart),
          color: Theme.of(context).textTheme.titleLarge?.color ?? AppColors.textPrimary,
          tooltip: 'Statistics',
        ),
        IconButton(
          onPressed: onSettingsPressed,
          icon: Icon(Icons.settings),
          color: Theme.of(context).textTheme.titleLarge?.color ?? AppColors.textPrimary,
          tooltip: 'Settings',
        ),
        SizedBox(width: 8),
      ],
    );
  }
}
