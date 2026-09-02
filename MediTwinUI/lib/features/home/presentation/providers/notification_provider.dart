import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final IconData icon;
  final Color color;
  final bool isRead;
  final String routePath;
  final dynamic routeExtra;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    this.isRead = false,
    required this.routePath,
    this.routeExtra,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? time,
    IconData? icon,
    Color? color,
    bool? isRead,
    String? routePath,
    dynamic routeExtra,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      time: time ?? this.time,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isRead: isRead ?? this.isRead,
      routePath: routePath ?? this.routePath,
      routeExtra: routeExtra ?? this.routeExtra,
    );
  }
}

class NotificationNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        title: 'Đến giờ uống Panadol Extra',
        body:
            'Vui lòng uống Panadol Extra (1 viên) theo lịch trình sáng của bạn.',
        time: now.subtract(const Duration(minutes: 10)),
        icon: Icons.medication_rounded,
        color: const Color(0xFF2196F3),
        isRead: false,
        routePath: '/home',
      ),
      AppNotification(
        id: 'n2',
        title: 'BS. Trần Văn A đã phản hồi',
        body:
            'Bác sĩ đã trả lời câu hỏi của bạn về tương tác thuốc trong phòng tư vấn.',
        time: now.subtract(const Duration(hours: 1)),
        icon: Icons.chat_bubble_rounded,
        color: const Color(0xFF4CAF50),
        isRead: false,
        routePath: '/chat',
        routeExtra: {'doctorId': 'doc_01', 'title': 'BS. Trần Văn A'},
      ),
      AppNotification(
        id: 'n3',
        title: 'Nhắc nhở lịch tiêm nhắc Cúm',
        body: 'Lịch tiêm phòng viêm gan B sắp diễn ra sau 3 ngày nữa.',
        time: now.subtract(const Duration(days: 1, hours: 2)),
        icon: Icons.vaccines_rounded,
        color: const Color(0xFFFF9800),
        isRead: true,
        routePath: '/health',
      ),
    ];
  }

  void markAsRead(String id) {
    state = state
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
  }

  void markAllAsRead() {
    state = state.map((n) => n.copyWith(isRead: true)).toList();
  }

  void deleteNotification(String id) {
    state = state.where((n) => n.id != id).toList();
  }

  void addNotification(AppNotification notif) {
    state = [notif, ...state];
  }
}

final notificationProvider =
    NotifierProvider<NotificationNotifier, List<AppNotification>>(() {
      return NotificationNotifier();
    });
