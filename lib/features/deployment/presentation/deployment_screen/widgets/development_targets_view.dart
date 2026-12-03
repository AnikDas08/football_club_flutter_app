import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:football_club/component/text/common_text.dart';
import 'package:football_club/config/api/api_end_point.dart';
import 'package:football_club/features/deployment/presentation/deployment_screen/controller/deployment_controller.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class DevelopmentTargetsView extends StatelessWidget {
  const DevelopmentTargetsView({super.key});

  Widget _buildCoachAvatar(String path) {
    final clean = path.trim();
    if (clean.isEmpty) {
      return Container(
        width: 32.w,
        height: 32.h,
        color: const Color(0xFF111A2E),
        alignment: Alignment.center,
        child: Icon(Icons.person_rounded, color: const Color(0xFF8E9BAE), size: 18.sp),
      );
    }

    if (File(clean).existsSync()) {
      return Image.file(
        File(clean),
        fit: BoxFit.cover,
        width: 32.w,
        height: 32.h,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 32.w,
          height: 32.h,
          color: const Color(0xFF111A2E),
          alignment: Alignment.center,
          child: Icon(Icons.person_rounded, color: const Color(0xFF8E9BAE), size: 18.sp),
        ),
      );
    }

    final fullUrl = ApiEndPoint.getFullImageUrl(clean);
    debugPrint('📸 [Development Targets Coach Avatar URL]: "$fullUrl" (Raw: "$path")');

    if (fullUrl.isNotEmpty && fullUrl.startsWith('http')) {
      return Image.network(
        fullUrl,
        fit: BoxFit.cover,
        width: 32.w,
        height: 32.h,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: 32.w,
            height: 32.h,
            color: const Color(0xFF111A2E),
            alignment: Alignment.center,
            child: Icon(Icons.person_rounded, color: const Color(0xFF8E9BAE), size: 18.sp),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ [Image.network Error - Development Target Coach]: $error | URL: $fullUrl');
          return Container(
            width: 32.w,
            height: 32.h,
            color: const Color(0xFF111A2E),
            alignment: Alignment.center,
            child: Icon(Icons.person_rounded, color: const Color(0xFF8E9BAE), size: 18.sp),
          );
        },
      );
    }

    return Container(
      width: 32.w,
      height: 32.h,
      color: const Color(0xFF111A2E),
      alignment: Alignment.center,
      child: Icon(Icons.person_rounded, color: const Color(0xFF8E9BAE), size: 18.sp),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DeploymentController>();

    return Obx(() {
      if (controller.isTargetsLoading.value) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: const Center(
            child: CupertinoActivityIndicator(color: Colors.white, radius: 14),
          ),
        );
      }

      final allTargets = controller.targetsList;
      if (allTargets.isEmpty) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: const Center(
            child: CommonText(
              text: "No targets available",
              fontSize: 14,
              color: Color(0xFF8E9BAE),
            ),
          ),
        );
      }

      final activeTargets = allTargets
          .where((t) => t.status.toLowerCase() != 'completed')
          .toList();
      final completedTargets = allTargets
          .where((t) => t.status.toLowerCase() == 'completed')
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active Targets List
          if (activeTargets.isNotEmpty)
            ...activeTargets.map((target) {
              return Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: _buildActiveTargetCard(
                  title: target.title,
                  description: target.description,
                  coachName: target.coachName.isNotEmpty
                      ? target.coachName
                      : "Coach",
                  coachAvatar: target.coachImage,
                  progress: (target.progress / 100.0).clamp(0.0, 1.0),
                  dueDate: target.dueFormatted.isNotEmpty
                      ? target.dueFormatted
                      : target.dueDate,
                  statusText: target.status,
                ),
              );
            }),

          // Completed Section
          if (completedTargets.isNotEmpty) ...[
            SizedBox(height: 8.h),
            const CommonText(
              text: "COMPLETED",
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 1.0,
            ),
            SizedBox(height: 12.h),
            ...completedTargets.map((target) {
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildCompletedTargetItem(
                  title: target.title,
                  dateText: target.dueFormatted.isNotEmpty
                      ? target.dueFormatted
                      : target.dueDate,
                ),
              );
            }),
          ],
          SizedBox(height: 24.h),
        ],
      );
    });
  }

  Widget _buildActiveTargetCard({
    required String title,
    required String description,
    required String coachName,
    required String coachAvatar,
    required double progress,
    required String dueDate,
    required String statusText,
  }) {
    final percentageText = '${(progress * 100).toInt()}%';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1427).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CommonText(
                  text: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  textAlign: TextAlign.start,
                  maxLines: 2,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF091C4A),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFF1D4ED8).withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: CommonText(
                  text: statusText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          // Description
          if (description.trim().isNotEmpty)
            _ExpandableTargetDescription(description: description),
          SizedBox(height: 12.h),

          // Coach Avatar & Name
          Row(
            children: [
              Container(
                width: 32.w,
                height: 32.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                child: ClipOval(
                  child: _buildCoachAvatar(coachAvatar),
                ),
              ),
              SizedBox(width: 8.w),
              CommonText(
                text: coachName,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.85),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Progress Label & percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CommonText(
                text: "Progress",
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF8E9BAE),
              ),
              CommonText(
                text: percentageText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2563EB),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          // Progress Bar Track
          Container(
            height: 6.h,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Due Date
          CommonText(
            text: dueDate,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF8E9BAE),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedTargetItem({
    required String title,
    required String dateText,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1427).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.h,
                  decoration: const BoxDecoration(
                    color: Color(0xFF064E3B),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.check,
                    color: const Color(0xFF10B981),
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CommonText(
                    text: title,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    textAlign: TextAlign.start,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          CommonText(
            text: dateText,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF8E9BAE),
          ),
        ],
      ),
    );
  }
}

class _ExpandableTargetDescription extends StatefulWidget {
  const _ExpandableTargetDescription({required this.description});

  final String description;

  @override
  State<_ExpandableTargetDescription> createState() =>
      _ExpandableTargetDescriptionState();
}

class _ExpandableTargetDescriptionState
    extends State<_ExpandableTargetDescription> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final textStyle = GoogleFonts.inter(
      fontSize: 13.sp,
      fontWeight: FontWeight.w400,
      color: const Color(0xFF8E9BAE),
      height: 1.4,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: widget.description, style: textStyle),
          maxLines: 2,
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);

        final hasOverflow = textPainter.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topLeft,
              child: Text(
                widget.description,
                style: textStyle,
                textAlign: TextAlign.start,
                maxLines: _isExpanded ? null : 2,
                overflow:
                    _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
            if (hasOverflow)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: CommonText(
                    text: _isExpanded ? 'See less' : 'See more',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
