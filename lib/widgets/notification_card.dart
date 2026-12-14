import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// بطاقة إشعار وارد: جرس (داكن للجديد ورمادي للمقروء)، عنوان ونص ووقت،
/// وزر «عرض الصيدلية»، ونقطة حمراء عند عدم القراءة.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.title,
    required this.body,
    required this.timeText,
    required this.unread,
    required this.onView,
  });

  final String title;
  final String body;
  final String timeText;
  final bool unread;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 9.5, 12, 6.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: unread ? AppColors.navy : AppColors.notificationRead,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications,
                      size: 21, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          body,
                          style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              height: 1.3),
                        ),
                        const SizedBox(height: 3.7),
                        Row(
                          children: [
                            SizedBox(
                              height: 22,
                              child: ElevatedButton(
                                onPressed: onView,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.teal,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  minimumSize: const Size(90, 22),
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: const StadiumBorder(),
                                  textStyle: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      height: 1.1),
                                ),
                                child: const Text('عرض الصيدلية'),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              timeText,
                              style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                  height: 1.2),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (unread)
            PositionedDirectional(
              top: 14,
              end: 9,
              child: Container(
                key: const ValueKey('unread-dot'),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.badge,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
