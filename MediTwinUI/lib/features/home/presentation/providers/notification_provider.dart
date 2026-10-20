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
    return [];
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
