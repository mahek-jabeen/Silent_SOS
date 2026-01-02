import 'dart:io';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/contact.dart';

class MessageService {
  static final MessageService _instance = MessageService._internal();
  factory MessageService() => _instance;
  MessageService._internal();

  Future<bool> sendSMS(String phoneNumber, String message) async {
    try {
      // On Android, many SMS apps honor 'smsto:' with a body; 'sms:' may drop body.
      final scheme = Platform.isAndroid ? 'smsto' : 'sms';
      final uri = Uri(
        scheme: scheme,
        path: phoneNumber,
        queryParameters: {'body': message},
      );

      if (await canLaunchUrl(uri)) {
        final success = await launchUrl(uri);
        if (success) return true;
      }

      // Fallback: try without recipient, then copy message to clipboard
      final generic = Uri(scheme: scheme);
      if (await canLaunchUrl(generic)) {
        await Clipboard.setData(ClipboardData(text: message));
        await launchUrl(generic);
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> sendWhatsApp(String phoneNumber, String message) async {
    try {
      // Clean phone number (remove + and any non-digit characters except +)
      final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      final uri = Uri.parse(
        'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}',
      );

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> makeCall(String phoneNumber) async {
    try {
      final uri = Uri(scheme: 'tel', path: phoneNumber);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> sendMessage(Contact contact, String message) async {
    switch (contact.type) {
      case ContactType.sms:
        return await sendSMS(contact.phoneNumber, message);
      case ContactType.whatsapp:
        return await sendWhatsApp(contact.phoneNumber, message);
      case ContactType.call:
        return await makeCall(contact.phoneNumber);
    }
  }

  Future<List<bool>> sendToMultipleContacts(
    List<Contact> contacts,
    String message,
  ) async {
    final results = <bool>[];

    for (final contact in contacts) {
      if (contact.isEnabled) {
        final success = await sendMessage(contact, message);
        results.add(success);
      } else {
        results.add(false);
      }
    }

    return results;
  }

  String formatMessage(String template, String locationUrl) {
    return template.replaceAll('{location}', locationUrl);
  }

  String getDefaultMessageTemplate() {
    return 'SOS! I need help. My location: {location}';
  }

  bool isValidPhoneNumber(String phoneNumber) {
    // Basic phone number validation
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    return cleaned.length >= 10 && cleaned.length <= 15;
  }

  String cleanPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except +
    return phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
  }

  List<String> parseContactList(String rawContacts) {
    return rawContacts
        .split(RegExp(r'[\s,;]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}

