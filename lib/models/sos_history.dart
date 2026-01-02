import 'sos_event.dart';

class SOSHistory {
  final List<SOSEvent> events;
  final int maxEvents;

  const SOSHistory({
    required this.events,
    this.maxEvents = 50,
  });

  SOSHistory copyWith({
    List<SOSEvent>? events,
    int? maxEvents,
  }) {
    return SOSHistory(
      events: events ?? this.events,
      maxEvents: maxEvents ?? this.maxEvents,
    );
  }

  SOSHistory addEvent(SOSEvent event) {
    final newEvents = [event, ...events];
    // Keep only the most recent events up to maxEvents
    final limitedEvents = newEvents.take(maxEvents).toList();
    return copyWith(events: limitedEvents);
  }

  SOSHistory removeEvent(String eventId) {
    final newEvents = events.where((event) => event.id != eventId).toList();
    return copyWith(events: newEvents);
  }

  SOSHistory clear() {
    return copyWith(events: []);
  }

  SOSEvent? get lastEvent {
    if (events.isEmpty) return null;
    return events.first;
  }

  List<SOSEvent> get recentEvents {
    return events.take(10).toList();
  }

  List<SOSEvent> get successfulEvents {
    return events.where((event) => event.status.isSuccess).toList();
  }

  List<SOSEvent> get failedEvents {
    return events.where((event) => event.status.isFailure).toList();
  }

  int get totalEvents => events.length;
  int get successfulCount => successfulEvents.length;
  int get failedCount => failedEvents.length;

  double get successRate {
    if (totalEvents == 0) return 0.0;
    return successfulCount / totalEvents;
  }

  Map<String, dynamic> toJson() {
    return {
      'events': events.map((event) => event.toJson()).toList(),
      'maxEvents': maxEvents,
    };
  }

  factory SOSHistory.fromJson(Map<String, dynamic> json) {
    return SOSHistory(
      events: (json['events'] as List)
          .map((eventJson) =>
              SOSEvent.fromJson(eventJson as Map<String, dynamic>))
          .toList(),
      maxEvents: json['maxEvents'] as int? ?? 50,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SOSHistory &&
        other.events == events &&
        other.maxEvents == maxEvents;
  }

  @override
  int get hashCode {
    return events.hashCode ^ maxEvents.hashCode;
  }

  @override
  String toString() {
    return 'SOSHistory(events: ${events.length}, maxEvents: $maxEvents)';
  }
}

