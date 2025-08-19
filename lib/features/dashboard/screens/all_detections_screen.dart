import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:plant_analyzer/core/utils/app_extensions.dart';
import 'package:provider/provider.dart';

import '../../../core/models/detection.dart';
import '../../../core/providers/detection_provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../detection/screens/detection_result_screen.dart';

class AllDetectionsScreen extends StatelessWidget {
  const AllDetectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detections =
        Provider.of<DetectionProvider>(context).detections.reversed.toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16.sp,
            color: AppColors.darkGreen,
          ),
        ),
        title: Text(
          'All Detections',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        backgroundColor: AppColors.scaffoldBackground,
        elevation: 0,
      ),
      body: detections.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: EdgeInsets.all(20.w),
              itemCount: detections.length,
              separatorBuilder: (context, index) => 16.verticalSpace,
              itemBuilder: (context, index) {
                final detection = detections[index];
                return _buildDetectionListItem(context, detection);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_search_rounded,
              size: 50.sp, color: AppColors.mediumGrey),
          16.verticalSpace,
          Text(
            'No detections yet.',
            style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.mediumGrey),
          ),
          8.verticalSpace,
          Text(
            'Scan a plant from the dashboard to see your history.',
            textAlign: TextAlign.center,
            style:
                GoogleFonts.inter(fontSize: 14.sp, color: AppColors.mediumGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionListItem(BuildContext context, Detection detection) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetectionResultScreen(detection: detection),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.05),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                height: 80.h,
                width: 80.w,
                child: Image.file(
                  File(detection.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.lightGrey,
                      child: Center(
                        child: Icon(
                          Icons.eco_outlined,
                          size: 30.sp,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            16.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detection.plantName,
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  8.verticalSpace,
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: (detection.isHealthy
                              ? AppColors.success
                              : AppColors.warning)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      detection.diseaseStatus,
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: detection.isHealthy
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  10.verticalSpace,
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded,
                          size: 12.sp, color: AppColors.mediumGrey),
                      4.horizontalSpace,
                      Text(
                        DateFormat('MMM d, yyyy').format(detection.timestamp),
                        style: GoogleFonts.inter(
                            fontSize: 11.sp, color: AppColors.mediumGrey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.mediumGrey)
          ],
        ),
      ),
    );
  }
}
