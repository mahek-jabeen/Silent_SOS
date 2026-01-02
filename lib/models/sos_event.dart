import 'package:geolocator/geolocator.dart';

class SOSEvent {
  final String id;
  final DateTime timestamp;
  final String triggerType;
  final Position? location;
  final List<String> channels;
  final SOSStatus status;
  final String? message;
  final String? errorMessage;

  const SOSEvent({
    required this.id,
    required this.timestamp,
    required this.triggerType,
    this.location,
    required this.channels,
    required this.status,
    this.message,
    this.errorMessage,
  });

  SOSEvent copyWith({
    String? id,
    DateTime? timestamp,
    String? triggerType,
    Position? location,
    List<String>? channels,
    SOSStatus? status,
    String? message,
    String? errorMessage,
  }) {
    return SOSEvent(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      triggerType: triggerType ?? this.triggerType,
      location: location ?? this.location,
      channels: channels ?? this.channels,
      status: status ?? this.status,
      message: message ?? this.message,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'triggerType': triggerType,
      'location': location != null
          ? {
              'latitude': location!.latitude,
              'longitude': location!.longitude,
              'accuracy': location!.accuracy,
              'altitude': location!.altitude,
              'altitudeAccuracy': location!.altitudeAccuracy,
              'heading': location!.heading,
              'headingAccuracy': location!.headingAccuracy,
              'speed': location!.speed,
              'speedAccuracy': location!.speedAccuracy,
              'timestamp': location!.timestamp.toIso8601String(),
            }
          : null,
      'channels': channels,
      'status': status.toString(),
      'message': message,
      'errorMessage': errorMessage,
    };
  }

  factory SOSEvent.fromJson(Map<String, dynamic> json) {
    return SOSEvent(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      triggerType: json['triggerType'] as String,
      location: json['location'] != null
          ? Position(
              latitude: json['location']['latitude'] as double,
              longitude: json['location']['longitude'] as double,
              timestamp: json['location']['timestamp'] != null
                  ? DateTime.parse(json['location']['timestamp'] as String)
                  : DateTime.now(),
              accuracy: json['location']['accuracy'] as double? ?? 0.0,
              altitude: json['location']['altitude'] as double? ?? 0.0,
              altitudeAccuracy:
                  json['location']['altitudeAccuracy'] as double? ?? 0.0,
              heading: json['location']['heading'] as double? ?? 0.0,
              headingAccuracy:
                  json['location']['headingAccuracy'] as double? ?? 0.0,
              speed: json['location']['speed'] as double? ?? 0.0,
              speedAccuracy:
                  json['location']['speedAccuracy'] as double? ?? 0.0,
            )
          : null,
      channels: List<String>.from(json['channels'] as List),
      status: SOSStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => SOSStatus.pending,
      ),
      message: json['message'] as String?,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  String get formattedTimestamp {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  String get detailedTimestamp {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year} at ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  String get locationString {
    if (location == null) return 'Location unavailable';
    return '${location!.latitude.toStringAsFixed(5)}, ${location!.longitude.toStringAsFixed(5)}';
  }

  String get mapsUrl {
    if (location == null) return '';
    return 'https://maps.google.com/?q=${location!.latitude},${location!.longitude}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SOSEvent &&
        other.id == id &&
        other.timestamp == timestamp &&
        other.triggerType == triggerType &&
        other.location == location &&
        other.channels == channels &&
        other.status == status &&
        other.message == message &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        timestamp.hashCode ^
        triggerType.hashCode ^
        location.hashCode ^
        channels.hashCode ^
        status.hashCode ^
        message.hashCode ^
        errorMessage.hashCode;
  }

  @override
  String toString() {
    return 'SOSEvent(id: $id, timestamp: $timestamp, triggerType: $triggerType, location: $location, channels: $channels, status: $status, message: $message, errorMessage: $errorMessage)';
  }
}

enum SOSStatus {
  pending,
  sent,
  failed,
  cancelled,
}

extension SOSStatusExtension on SOSStatus {
  String get displayName {
    switch (this) {
      case SOSStatus.pending:
        return 'Pending';
      case SOSStatus.sent:
        return 'Sent';
      case SOSStatus.failed:
        return 'Failed';
      case SOSStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isSuccess => this == SOSStatus.sent;
  bool get isFailure => this == SOSStatus.failed;
  bool get isPending => this == SOSStatus.pending;
}
