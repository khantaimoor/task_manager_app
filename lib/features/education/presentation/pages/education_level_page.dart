import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/education_cubit.dart';
import '../../../task_management/presentation/pages/home_page.dart';

class EducationLevelPage extends StatelessWidget {
  const EducationLevelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),

              // Title
              Text(
                'Education level',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.secondaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 16),

              // Subtitle
              Text(
                AppConstants.appTagline,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

              const SizedBox(height: 48),

              // Education level options
              Expanded(
                child: ListView.builder(
                  itemCount: AppConstants.educationLevels.length,
                  itemBuilder: (context, index) {
                    final level = AppConstants.educationLevels[index];
                    return _buildEducationLevelItem(
                      context,
                      level['id'] as int,
                      level['name'] as String,
                      index,
                    );
                  },
                ),
              ),

              // Skip button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const HomePage(),
                      ),
                    );
                  },
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 800.ms, duration: 400.ms),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEducationLevelItem(
    BuildContext context,
    int id,
    String name,
    int index,
  ) {
    Color backgroundColor;
    Color iconBackgroundColor;

    switch (id) {
      case 1:
        backgroundColor = const Color(0xFFFFF9C4).withValues(alpha: 0.3);
        iconBackgroundColor = const Color(0xFFFFEB3B);
        break;
      case 2:
        backgroundColor = const Color(0xFFE8F5E9).withValues(alpha: 0.3);
        iconBackgroundColor = const Color(0xFF81C784);
        break;
      case 3:
        backgroundColor = const Color(0xFFE3F2FD).withValues(alpha: 0.3);
        iconBackgroundColor = const Color(0xFF90CAF9);
        break;
      case 4:
        backgroundColor = const Color(0xFFE3F2FD).withValues(alpha: 0.3);
        iconBackgroundColor = const Color(0xFF64B5F6);
        break;
      case 5:
        backgroundColor = const Color(0xFFF3E5F5).withValues(alpha: 0.3);
        iconBackgroundColor = const Color(0xFFCE93D8);
        break;
      default:
        backgroundColor = const Color(0xFFE0F7FA).withValues(alpha: 0.3);
        iconBackgroundColor = const Color(0xFF80DEEA);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: () {
          try {
            // Add error handling for education level selection
            context.read<EducationCubit>().selectEducationLevel(id);

            // Show a brief success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Selected: $name'),
                duration: const Duration(seconds: 1),
                backgroundColor: iconBackgroundColor,
              ),
            );

            // Use Future.delayed to prevent UI freeze. Capture navigator first
            final navigator = Navigator.of(context);
            Future.delayed(const Duration(milliseconds: 300), () {
              if (!navigator.mounted) return;
              navigator.pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const HomePage(),
                ),
              );
            });
          } catch (e) {
            // Show error message but don't crash
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('Error selecting education level: ${e.toString()}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: iconBackgroundColor.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getIconForLevel(id),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (200 * index).ms, duration: 400.ms);
  }

  IconData _getIconForLevel(int id) {
    switch (id) {
      case 1:
        return Icons.menu_book;
      case 2:
        return Icons.school;
      case 3:
        return Icons.school;
      case 4:
        return Icons.workspace_premium;
      case 5:
        return Icons.military_tech;
      default:
        return Icons.book;
    }
  }
}
