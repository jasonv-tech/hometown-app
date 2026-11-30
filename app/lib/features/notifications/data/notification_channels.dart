import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart' show Color;

/// The notification channel taxonomy (docs/20). Each maps to an OS channel with
/// its own importance; `alarms` is full-screen + max importance.
abstract final class NotificationChannels {
  static const messages = 'messages';
  static const appointments = 'appointments';
  static const alarms = 'alarms';
  static const aiActions = 'ai_actions';
  static const social = 'social';
  static const account = 'account';
  static const digest = 'digest';

  /// Brand teal — tints the small icon + title so notifications read as ours,
  /// not flat OS-grey. Also the notification-light color on devices with an LED.
  static const brand = Color(0xFF0D7365);

  static List<NotificationChannel> all() => [
    NotificationChannel(
      channelKey: messages,
      channelName: 'Messages',
      channelDescription: 'New customer messages',
      importance: NotificationImportance.High,
      defaultColor: brand,
      ledColor: brand,
      channelShowBadge: true,
    ),
    NotificationChannel(
      channelKey: appointments,
      channelName: 'Appointments',
      channelDescription: 'Appointment updates and reminders',
      importance: NotificationImportance.High,
      defaultColor: brand,
      ledColor: brand,
      channelShowBadge: true,
    ),
    NotificationChannel(
      channelKey: alarms,
      channelName: 'Alarms',
      channelDescription: 'Pre-job alarms and decisions',
      importance: NotificationImportance.Max,
      locked: true,
      defaultColor: brand,
      ledColor: brand,
    ),
    NotificationChannel(
      channelKey: aiActions,
      channelName: 'Auto actions',
      channelDescription: 'Things handled on your behalf',
      importance: NotificationImportance.Default,
      defaultColor: brand,
    ),
    NotificationChannel(
      channelKey: social,
      channelName: 'Social',
      channelDescription: 'Likes, comments and ratings',
      importance: NotificationImportance.Low,
      defaultColor: brand,
    ),
    NotificationChannel(
      channelKey: account,
      channelName: 'Account',
      channelDescription: 'Subscription, verification, security',
      importance: NotificationImportance.Default,
      defaultColor: brand,
    ),
    NotificationChannel(
      channelKey: digest,
      channelName: 'Digest',
      channelDescription: 'Weekly summaries',
      importance: NotificationImportance.Min,
      defaultColor: brand,
    ),
  ];
}
