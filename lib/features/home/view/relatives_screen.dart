import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/config/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'widgets/top_bar.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'widgets/home_bottom_nav_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RelativesScreen extends StatefulWidget {
  const RelativesScreen({super.key});

  @override
  State<RelativesScreen> createState() => _RelativesScreenState();
}

class _RelativesScreenState extends State<RelativesScreen> {
  late final HomeProvider _homeProvider = HomeProvider();
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // _homeProvider is initialized at field construction to avoid
    // late-initialization errors when the widget is rebuilt during hot reload.
    _loadMembers();
  }

  @override
  void dispose() {
    _homeProvider.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      final res = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (res is List) {
        setState(() => _members = List<Map<String, dynamic>>.from(res));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Load error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  String _getDisplayName(String name) {
    if (name.isEmpty) return '';
    if (name.length <= 3) return name;
    return '${name[0]}..';
  }

  String _timeAgo(String? date) {
    if (date == null) return '';
    final dt = DateTime.tryParse(date);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    return "${diff.inDays}d ago";
  }

  String _getHealthStatus(Map<String, dynamic> member) {
    // Determine health status based on health_score
    final score = member['health_score'];
    if (score != null) {
      if (score >= 70) return 'stable';
      if (score >= 40) return 'attention';
    }
    return member['health_status'] ?? 'stable';
  }

  @override
  Widget build(BuildContext context) {
    // Separate members by status
    final stableMembers = _members.where((m) {
      final status = _getHealthStatus(m);
      return status == 'stable';
    }).toList();
    
    final attentionMembers = _members.where((m) {
      final status = _getHealthStatus(m);
      return status != 'stable';
    }).toList();

    return SafeArea(
      child: Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(72.h),
        child: TopBar(
          onMenuTap: () => Scaffold.of(context).openDrawer(),
          onNotificationTap: () {},
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // LINK NEW RELATIVE BUTTON (exactly like image)
                          GestureDetector(
                            onTap: () => _showAddRelativeDialog(context),
                            child: DottedBorder(
                              color: const Color(0xFF4CAF50),
                              strokeWidth: 1.5,
                              borderType: BorderType.RRect,
                              radius: Radius.circular(16.r),
                              dashPattern: [6, 6],
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 36.w,
                                      height: 36.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4CAF50).withOpacity(0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.add,
                                        color: const Color(0xFF4CAF50),
                                        size: 20.sp,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      "Link new relative",
                                      style: TextStyle(
                                        color: const Color(0xFF4CAF50),
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 24.h),

                          // NEED ATTENTION SECTION (exactly like image)
                          if (attentionMembers.isNotEmpty) ...[
                            Padding(
                              padding: EdgeInsets.only(left: 8.w),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8.w,
                                    height: 8.w,
                                    decoration: const BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    "NEED ATTENTION",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12.h),
                            ...attentionMembers.map((m) => _buildMemberCard(m)),
                            SizedBox(height: 24.h),
                          ],

                          // STABLE SECTION (exactly like image)
                          if (stableMembers.isNotEmpty) ...[
                            Padding(
                              padding: EdgeInsets.only(left: 8.w),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8.w,
                                    height: 8.w,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF4CAF50),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    "STABLE",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12.h),
                            ...stableMembers.map((m) => _buildMemberCard(m)),
                          ],

                          // Empty state
                          if (_members.isEmpty) ...[
                            SizedBox(height: 40.h),
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 80.w,
                                    height: 80.w,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.people_outline,
                                      size: 40.sp,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    "No relatives linked yet",
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "Tap 'Link new relative' to connect\nwith family members",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ChangeNotifierProvider<HomeProvider>.value(
        value: _homeProvider,
        child: Builder(builder: (ctx) => HomeBottomNavBar(provider: _homeProvider)),
      ),
    ),);
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final name = member['member_name'] ?? member['name'] ?? 'Unknown';
    final relationship = member['relationship'] ?? 'Family';
    final lastActive = member['updated_at'] ?? member['last_active'];
    final status = _getHealthStatus(member);
    final isStable = status == 'stable';
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with initial
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: isStable 
                  ? const Color(0xFF4CAF50).withOpacity(0.1)
                  : Colors.orange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _getInitials(name),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: isStable 
                      ? const Color(0xFF4CAF50)
                      : Colors.orange,
                ),
              ),
            ),
          ),
          
          SizedBox(width: 16.w),
          
          // Member info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_getDisplayName(name)} (${relationship[0].toUpperCase()})',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Last updated: ${_timeAgo(lastActive)}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // Disconnect button (pink pill)
          GestureDetector(
            onTap: () => _showDisconnectDialog(context, name, member['id']),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEF1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.link_off,
                    color: const Color(0xFFD9485A),
                    size: 14.sp,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    "Disconnect",
                    style: TextStyle(
                      color: const Color(0xFFD9485A),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddRelativeDialog(BuildContext context) async {
    final idController = TextEditingController();
    final relationshipController = TextEditingController();
    
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                "Add Relative",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Afia ID Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Afia ID",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: idController,
                    decoration: InputDecoration(
                      hintText: "Enter Afia ID (e.g., 8829-102)",
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey.shade400,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: EdgeInsets.all(16.w),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Ask your relative for their unique Afia ID",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 20.h),
              
              // Relationship Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Relationship",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: relationshipController,
                    decoration: InputDecoration(
                      hintText: "Select relationship",
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey.shade400,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: EdgeInsets.all(16.w),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16.h),
              
              // Note
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18.sp,
                      color: Colors.blue.shade700,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        "Your relative will receive a notification to accept or decline your request to view their health data.",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.blue.shade700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                            final afia = idController.text.trim();
                            final relationship = relationshipController.text.trim();
                            if (afia.isEmpty || relationship.isEmpty) return;
                            final user = SupabaseService.client.auth.currentUser;
                            if (user == null) return;
                            try {
                              final inserted = await SupabaseService.client
                                  .from('family_members')
                                  .insert({
                                    'user_id': user.id,
                                    'member_afia_id': afia,
                                    'relationship': relationship,
                                    'created_at': DateTime.now().toIso8601String(),
                                    'status': 'pending',
                                  })
                                  .select()
                                  .single();

                              if (context.mounted) {
                                Navigator.pop(context, true);

                                // If we got the inserted row back, show it immediately in the list.
                                if (inserted is Map<String, dynamic>) {
                                  setState(() {
                                    _members.insert(0, Map<String, dynamic>.from(inserted));
                                  });
                                } else {
                                  // Fallback: refresh from backend
                                  _loadMembers();
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Request sent')),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to send request: $e')),
                                );
                              }
                            }
                          },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Send Request",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.arrow_forward,
                            size: 16.sp,
                            color: Colors.white,
                          ),
                        ],
                      ),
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

  Future<void> _showDisconnectDialog(BuildContext context, String name, String id) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Warning Icon
              Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_rounded,
                  color: Colors.red,
                  size: 30.sp,
                ),
              ),
              
              SizedBox(height: 16.h),
              
              // Title
              Text(
                "Disconnect Relative",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              
              SizedBox(height: 12.h),
              
              // Message
              Text(
                'Are you sure you want to disconnect "$name"? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                  height: 1.3,
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await SupabaseService.client
                              .from('family_members')
                              .delete()
                              .eq('id', id);
                          if (context.mounted) {
                            Navigator.pop(context, true);
                            _loadMembers();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            Navigator.pop(context, false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to disconnect: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                      ),
                      child: Text(
                        "Disconnect",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
}