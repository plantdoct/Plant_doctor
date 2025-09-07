import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/models/detection.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/detection_provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_extensions.dart';
import '../../detection/screens/detection_result_screen.dart';
import 'all_detections_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fadeAnimation,
              child: CustomScrollView(
                slivers: [
                  _buildSliverAppBar(user),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          20.verticalSpace,
                          _buildQuickStats(),
                          24.verticalSpace,
                          _buildMainCTA(),
                          32.verticalSpace,
                          _buildRecentDetections(),
                          32.verticalSpace,
                          _buildPlantCareTips(),
                          32.verticalSpace,
                          _buildHealthInsights(),
                          40.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSliverAppBar(user) {
    return SliverAppBar(
      expandedHeight: 140.h,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.scaffoldBackground,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.scaffoldBackground,
                AppColors.paleGreen.withOpacity(0.3),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24.r,
                        backgroundColor: AppColors.primaryGreen,
                        backgroundImage: user.photoURL != null
                            ? NetworkImage(user.photoURL!)
                            : null,
                        child: user.photoURL == null
                            ? Icon(
                                Icons.person_rounded,
                                size: 24.sp,
                                color: AppColors.white,
                              )
                            : null,
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.mediumGrey,
                              ),
                            ),
                            Text(
                              user.displayName?.split(' ').first ??
                                  'Plant Lover',
                              style: GoogleFonts.inter(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          ).signOut();
                        },
                        icon: Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(10.r),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.05),
                                blurRadius: 8.r,
                                offset: Offset(0, 2.h),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.logout_rounded,
                            color: AppColors.darkGrey,
                            size: 20.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  20.verticalSpace,
                  Text(
                    'Your plants are looking healthy! 🌱',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Consumer<DetectionProvider>(
      builder: (context, detectionProvider, child) {
        final detections = detectionProvider.detections;
        final healthyCount = detections.where((d) => d.isHealthy).length;
        final needsAttentionCount = detections.length - healthyCount;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                detections.length.toString(),
                'Plants\nScanned',
                AppColors.primaryGreen,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: _buildStatCard(
                healthyCount.toString(),
                'Healthy\nPlants',
                AppColors.success,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: _buildStatCard(
                needsAttentionCount.toString(),
                'Need\nAttention',
                AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.08),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          4.verticalSpace,
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.mediumGrey,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCTA() {
    return Consumer<DetectionProvider>(
      builder: (context, detectionProvider, child) {
        return Stack(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24.r),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.lightGreen],
                ),
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withOpacity(0.3),
                    blurRadius: 16.r,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      size: 40.sp,
                      color: AppColors.white,
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    'Analyze Your Plant',
                    style: GoogleFonts.inter(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  8.verticalSpace,
                  Text(
                    'Take a photo or upload an image to detect diseases instantly',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.white.withOpacity(0.9),
                      height: 1.4,
                    ),
                  ),
                  20.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: _buildCTAButton(
                          'Take Photo',
                          Icons.camera_alt_rounded,
                          () => _handleDetection(context, ImageSource.camera),
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: _buildCTAButton(
                          'Upload Image',
                          Icons.photo_library_rounded,
                          () => _handleDetection(context, ImageSource.gallery),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (detectionProvider.isLoading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _handleDetection(BuildContext context, ImageSource source) async {
    final detectionProvider = Provider.of<DetectionProvider>(
      context,
      listen: false,
    );
    final success = await detectionProvider.performDetection(source);

    if (success) {
      final newDetection = detectionProvider.currentDetection;
      if (newDetection != null && context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetectionResultScreen(detection: newDetection),
          ),
        );
      }
    } else {
      if (context.mounted && detectionProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(detectionProvider.error!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Widget _buildCTAButton(String label, IconData icon, VoidCallback onTap) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20.sp, color: AppColors.primaryGreen),
              8.horizontalSpace,
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentDetections() {
    return Consumer<DetectionProvider>(
      builder: (context, detectionProvider, child) {
        final detections = detectionProvider.detections;

        if (detections.isEmpty) {
          return Center(
            child: Column(
              children: [
                Icon(
                  Icons.image_search_rounded,
                  size: 40.sp,
                  color: AppColors.mediumGrey,
                ),
                8.verticalSpace,
                Text(
                  'No detections yet. Scan a plant to begin!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(color: AppColors.mediumGrey),
                ),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Detections',
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AllDetectionsScreen(),
                      ),
                    );
                  },
                  child: Text(
                    'View All',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
            16.verticalSpace,
            SizedBox(
              height: 200.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: detections.length,
                separatorBuilder: (context, index) => 12.horizontalSpace,
                itemBuilder: (context, index) {
                  final detection = detections[index];
                  return _buildDetectionCard(
                    detection: detection,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetectionResultScreen(detection: detection),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetectionCard({
    required Detection detection,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160.w,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.08),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                height: 100.h,
                width: double.infinity,
                child: Image.file(
                  File(detection.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.lightGrey,
                      child: Center(
                        child: Icon(
                          Icons.eco_outlined,
                          size: 40.sp,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            12.verticalSpace,
            Text(
              detection.plantName,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            4.verticalSpace,
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color:
                    (detection.isHealthy
                            ? AppColors.success
                            : AppColors.warning)
                        .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                detection.diseaseStatus,
                style: GoogleFonts.inter(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: detection.isHealthy
                      ? AppColors.success
                      : AppColors.warning,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantCareTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Plant Doctor Tips',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        16.verticalSpace,
        _buildTipCard(
          'Watering Schedule',
          'Water your plants early morning for best absorption',
          Icons.water_drop_rounded,
          AppColors.info,
        ),
        12.verticalSpace,
        _buildTipCard(
          'Sunlight Exposure',
          'Most plants need 6-8 hours of indirect sunlight daily',
          Icons.wb_sunny_rounded,
          AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildTipCard(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, size: 24.sp, color: color),
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGreen,
                  ),
                ),
                4.verticalSpace,
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mediumGrey,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthInsights() {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.1),
            AppColors.paleGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insights_rounded,
                size: 24.sp,
                color: AppColors.primaryGreen,
              ),
              12.horizontalSpace,
              Text(
                'Health Insights',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          16.verticalSpace,
          Text(
            'Your plant collection has improved by 15% this month! Keep up the great work.',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.darkGrey,
              height: 1.4,
            ),
          ),
          16.verticalSpace,
          Row(
            children: [
              Icon(
                Icons.trending_up_rounded,
                size: 16.sp,
                color: AppColors.success,
              ),
              8.horizontalSpace,
              Text(
                'Overall plant health: Excellent',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
