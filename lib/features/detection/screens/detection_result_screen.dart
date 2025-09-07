import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:plant_doctor/core/models/detection.dart';
import 'package:plant_doctor/core/utils/app_colors.dart';
import 'package:plant_doctor/core/utils/app_extensions.dart';

class DetectionResultScreen extends StatelessWidget {
  final Detection detection;

  const DetectionResultScreen({super.key, required this.detection});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 16.sp, color: AppColors.darkGreen),
        ),
        title: Text(
          'Detection Result',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        backgroundColor: AppColors.scaffoldBackground,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageCard(),
            24.verticalSpace,
            _buildPrimaryResultCard(),
            24.verticalSpace,
            _buildDescriptionSection(),
            24.verticalSpace,
            _buildPreventionSection(),
            24.verticalSpace,
            _buildControlSection(),
            24.verticalSpace,
            _buildOtherPredictions(),
            24.verticalSpace,
            _buildDetailsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard() {
    return Container(
      height: 250.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.1),
            blurRadius: 16.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Image.file(
          File(detection.imagePath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildPrimaryResultCard() {
    if (!detection.isValidDetection) {
      return Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 48.sp,
              ),
            ),
            16.verticalSpace,
            Text(
              'Unable to identify disease in image',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
              textAlign: TextAlign.center,
            ),
            8.verticalSpace,
            Text(
              'This may be because the image is invalid or lacks the required resolution for accurate detection.',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.mediumGrey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            16.verticalSpace,
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text(
            //       'Confidence Score',
            //       style: GoogleFonts.inter(
            //         fontSize: 14.sp,
            //         fontWeight: FontWeight.w500,
            //         color: AppColors.mediumGrey,
            //       ),
            //     ),
            //     Text(
            //       '${(detection.predictions.first.score * 100).toStringAsFixed(2)}%',
            //       style: GoogleFonts.inter(
            //         fontSize: 16.sp,
            //         fontWeight: FontWeight.bold,
            //         color: AppColors.error,
            //       ),
            //     ),
            //   ],
            // ),
          ],
        ),
      );
    }

    final statusColor =
        detection.isHealthy ? AppColors.success : AppColors.warning;

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  detection.isHealthy
                      ? Icons.check_circle_outline_rounded
                      : Icons.warning_amber_rounded,
                  color: statusColor,
                  size: 28.sp,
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
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    4.verticalSpace,
                    Text(
                      detection.diseaseStatus,
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          20.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Confidence Score',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mediumGrey,
                ),
              ),
              Text(
                '${(detection.predictions.first.score * 100).toStringAsFixed(2)}%',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          12.verticalSpace,
          LinearProgressIndicator(
            value: detection.predictions.first.score,
            backgroundColor: AppColors.lightGrey,
            color: statusColor,
            minHeight: 8.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherPredictions() {
    if (!detection.isValidDetection) return const SizedBox.shrink();
    final otherPredictions = detection.predictions.skip(1).toList();
    if (otherPredictions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Other Possibilities',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        16.verticalSpace,
        Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: otherPredictions.length,
            separatorBuilder: (context, index) => Divider(
              color: AppColors.lightGrey,
              height: 24.h,
            ),
            itemBuilder: (context, index) {
              final prediction = otherPredictions[index];
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      prediction.label
                          .replaceAll('___', ' - ')
                          .replaceAll('_', ' '),
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ),
                  8.horizontalSpace,
                  Text(
                    '${(prediction.score * 100).toStringAsFixed(1)}%',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mediumGrey,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_rounded,
                  size: 16.sp, color: AppColors.mediumGrey),
              8.horizontalSpace,
              Text(
                DateFormat('MMM d, yyyy').format(detection.timestamp),
                style: GoogleFonts.inter(
                    fontSize: 12.sp, color: AppColors.mediumGrey),
              ),
            ],
          ),
          Row(
            children: [
              Icon(Icons.access_time_filled_rounded,
                  size: 16.sp, color: AppColors.mediumGrey),
              8.horizontalSpace,
              Text(
                DateFormat('h:mm a').format(detection.timestamp),
                style: GoogleFonts.inter(
                    fontSize: 12.sp, color: AppColors.mediumGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection() {
    if (!detection.isValidDetection) return const SizedBox.shrink();
    final pred = detection.predictions.first;
    if (pred.description == null || pred.description!.isEmpty)
      return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.info,
                  size: 24.sp,
                ),
              ),
              12.horizontalSpace,
              Text(
                'Description',
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          16.verticalSpace,
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.info.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Text(
              pred.description!,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreventionSection() {
    if (!detection.isValidDetection) return const SizedBox.shrink();
    final pred = detection.predictions.first;
    if (pred.prevention == null || pred.prevention!.isEmpty)
      return const SizedBox.shrink();

    // Use the already selected prevention tips
    final preventionTips = pred.prevention!;

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: AppColors.success,
                  size: 24.sp,
                ),
              ),
              12.horizontalSpace,
              Text(
                'Prevention Tips',
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          16.verticalSpace,
          ...preventionTips.map((tip) => Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.success.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 2.h),
                      width: 6.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        tip,
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.darkGrey,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildControlSection() {
    if (!detection.isValidDetection) return const SizedBox.shrink();
    final pred = detection.predictions.first;
    if (pred.control == null || pred.control!.isEmpty)
      return const SizedBox.shrink();

    // Use the already selected control methods
    final controlMethods = pred.control!;

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.healing_outlined,
                  color: AppColors.warning,
                  size: 24.sp,
                ),
              ),
              12.horizontalSpace,
              Text(
                'Control Methods',
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          16.verticalSpace,
          ...controlMethods.map((method) => Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.warning.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 2.h),
                      width: 6.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        method,
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.darkGrey,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
