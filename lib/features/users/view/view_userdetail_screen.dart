import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_dialouge.dart';
import 'package:visamanager/core/widgets/custom_snackbar.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class ViewUserDetailScreen extends StatefulWidget {
  final UserModel user;

  const ViewUserDetailScreen({super.key, required this.user});
  factory ViewUserDetailScreen.fromModel(UserModel user) =>
      ViewUserDetailScreen(user: user);

  @override
  State<ViewUserDetailScreen> createState() => _ViewUserDetailScreenState();
}

class _ViewUserDetailScreenState extends State<ViewUserDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "-";
    return DateFormat('dd-MM-yyyy').format(date);
  }

  Future<void> _deleteUser(BuildContext context) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Delete User',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, _, _) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        );

        return FadeTransition(
          opacity: fade,
          child: CustomDialog(
            title: "Delete User?",
            message:
                "Are you sure you want to delete ${widget.user.name}? This action cannot be undone.",
            confirmText: "Delete",
            cancelText: "Cancel",
            confirmColor: Colors.redAccent,
            icon: Icons.delete_forever_rounded,
            onConfirm: () async {
              try {
                Navigator.of(context).pop();

                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(widget.user.id)
                    .delete();

                if (context.mounted) {
                  ToastUtils.showSnackbar(
                    context: context,
                    message: "${widget.user.name} deleted successfully",
                    backgroundColor: Colors.red,
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ToastUtils.showSnackbar(
                    context: context,
                    message: "Failed to delete user: $e",
                    backgroundColor: Colors.red,
                  );
                }
              }
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double fontSize = Responsive.isMobile(context) ? 14.0 : 16.0;
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return Scaffold(
      appBar: const CustomAppBar(
        showBackButton: true,
        title: "User Details",
        showLogo: false,
        showLogout: false,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.05,
            vertical: h * 0.005,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Profile Header
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.navbarselectediconcolor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(w * 0.04),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: w * 0.1,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: w * 0.1,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(width: w * 0.04),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: w * 0.05,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: h * 0.005),
                          Text(
                            "Passport: ${widget.user.passportNumber}",
                            style: TextStyle(
                              fontSize: w * 0.035,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: h * 0.01),

              // ✅ User Details Card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.05,
                  vertical: h * 0.025,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      "Father's Name",
                      widget.user.fatherName,
                      fontSize,
                    ),
                    _buildDetailRow("Phone", widget.user.phone, fontSize),
                    _buildDetailRow(
                      "CNIC Number",
                      widget.user.cnicNumber,
                      fontSize,
                    ),
                    _buildDetailRow(
                      "CNIC Expiry",
                      _formatDate(widget.user.cnicExpiryDate),
                      fontSize,
                    ),
                    _buildDetailRow(
                      "Passport Number",
                      widget.user.passportNumber,
                      fontSize,
                    ),
                    _buildDetailRow(
                      "Passport Expiry",
                      _formatDate(widget.user.passportExpiryDate),
                      fontSize,
                    ),

                    // 🟢 Highlighted statuses (only colored text)
                    _buildDetailRow(
                      "Passport Status",
                      widget.user.passportStatus,
                      fontSize,
                    ),
                    _buildDetailRow("Country", widget.user.country, fontSize),
                    _buildDetailRow(
                      "Case Status",
                      widget.user.caseStatus,
                      fontSize,
                    ),

                    _buildDetailRow(
                      "Passport Received",
                      _formatDate(widget.user.caseStatusDate),
                      fontSize,
                    ),
                    _buildDetailRow(
                      "Paid Fee",
                      "PKR ${widget.user.paidFee.toStringAsFixed(2)}",
                      fontSize,
                    ),
                    _buildDetailRow(
                      "Remaining Fee",
                      "PKR ${widget.user.remainingFee.toStringAsFixed(2)}",
                      fontSize,
                    ),
                    _buildDetailRow("Agent", widget.user.agentId, fontSize),
                  ],
                ),
              ),

              SizedBox(height: h * 0.02),

              // ✅ Action Buttons
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.navbarselectediconcolor,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.3,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        label: const Text(
                          "Edit",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(vertical: h * 0.018),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.editUser,
                            arguments: widget.user,
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: w * 0.05),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      label: const Text(
                        "Delete",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: EdgeInsets.symmetric(vertical: h * 0.018),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                        shadowColor: Colors.redAccent.withValues(alpha: 0.4),
                      ),
                      onPressed: () => _deleteUser(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ Detail Row Builder (only text highlight for statuses)
  Widget _buildDetailRow(String label, String value, double fontSize) {
    final normalized = value.toLowerCase();

    Color getStatusColor() {
      if (normalized.contains("pending")) return Colors.orangeAccent;
      if (normalized.contains("approved")) return Colors.green;
      if (normalized.contains("rejected")) return Colors.redAccent;
      if (normalized.contains("processing")) return AppColors.primaryColor;
      return Colors.grey[800]!;
    }

    final isStatus = label.toLowerCase().contains("status");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              "$label:",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: fontSize,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: isStatus ? FontWeight.bold : FontWeight.normal,
                color: isStatus ? getStatusColor() : Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
