import 'package:flutter/foundation.dart';
import '../models/sos_event.dart';
import '../models/sos_history.dart';
import '../services/location_service.dart';
import '../services/sensor_service.dart';
import '../services/message_service.dart';
import '../models/contact.dart';

class SOSProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final SensorService _sensorService = SensorService();
  final MessageService _messageService = MessageService();

  // State variables
  bool _isMonitoring = false;
  bool _isConnected = true;
  bool _isFaceDown = false;
  String _status = 'Idle';
  SOSHistory _history = const SOSHistory(events: []);
  List<Contact> _contacts = [];
  String _messageTemplate = 'SOS! I need help. My location: {location}';
  bool _enableShake = true;
  bool _enableFaceDown = true;
  bool _isLoading = false;

  // Getters
  bool get isMonitoring => _isMonitoring;
  bool get isConnected => _isConnected;
  bool get isFaceDown => _isFaceDown;
  String get status => _status;
  SOSHistory get history => _history;
  List<Contact> get contacts => _contacts;
  String get messageTemplate => _messageTemplate;
  bool get enableShake => _enableShake;
  bool get enableFaceDown => _enableFaceDown;
  bool get isLoading => _isLoading;
  SOSEvent? get lastEvent => _history.lastEvent;

  // Initialize the provider
  void initialize() {
    _sensorService.initialize(
      onShakeTriple: _handleShakeTrigger,
      onFaceDownForDuration: _handleFaceDownTrigger,
      onFaceDownStatus: _updateFaceDownStatus,
    );
  }

  // Monitoring control
  void toggleMonitoring() {
    if (_isMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }

  void startMonitoring() {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _status = 'Monitoring…';
    _sensorService.start();
    notifyListeners();
  }

  void stopMonitoring() {
    if (!_isMonitoring) return;

    _isMonitoring = false;
    _status = 'Idle';
    _sensorService.stop();
    notifyListeners();
  }

  // Sensor event handlers
  void _handleShakeTrigger() {
    if (!_isMonitoring || !_enableShake) return;
    _triggerSOS('Shake x3');
  }

  void _handleFaceDownTrigger() {
    if (!_isMonitoring || !_enableFaceDown) return;
    _triggerSOS('Face-down 5s');
  }

  void _updateFaceDownStatus(bool isFaceDown) {
    _isFaceDown = isFaceDown;
    notifyListeners();
  }

  // Manual SOS trigger
  Future<void> triggerManualSOS({String reason = 'Manual Test'}) async {
    await _triggerSOS(reason);
  }

  // Main SOS trigger logic
  Future<void> _triggerSOS(String triggerType) async {
    if (_isLoading) return;

    _isLoading = true;
    _status = 'Fetching location…';
    notifyListeners();

    try {
      // Get current location
      final position = await _locationService.getCurrentLocation();
      if (position == null) {
        _status = 'Location unavailable';
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Create SOS event
      final event = SOSEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        triggerType: triggerType,
        location: position,
        channels: _getEnabledChannels(),
        status: SOSStatus.pending,
        message: _messageTemplate.replaceAll(
            '{location}', _locationService.getMapsUrl(position)),
      );

      // Add to history
      _history = _history.addEvent(event);
      _status = 'Dispatching alerts…';
      notifyListeners();

      // Send messages
      if (_isConnected && _contacts.isNotEmpty) {
        final enabledContacts = _contacts.where((c) => c.isEnabled).toList();
        final results = await _messageService.sendToMultipleContacts(
          enabledContacts,
          event.message!,
        );

        final successCount = results.where((r) => r).length;
        if (successCount > 0) {
          _status = 'Alert sent';
          _history = _history.copyWith(
            events: _history.events.map((e) {
              if (e.id == event.id) {
                return e.copyWith(status: SOSStatus.sent);
              }
              return e;
            }).toList(),
          );
        } else {
          _status = 'No app available';
          _history = _history.copyWith(
            events: _history.events.map((e) {
              if (e.id == event.id) {
                return e.copyWith(status: SOSStatus.failed);
              }
              return e;
            }).toList(),
          );
        }
      } else {
        _status =
            _isConnected ? 'No contacts configured' : 'Offline: alert queued';
        _history = _history.copyWith(
          events: _history.events.map((e) {
            if (e.id == event.id) {
              return e.copyWith(status: SOSStatus.failed);
            }
            return e;
          }).toList(),
        );
      }
    } catch (e) {
      _status = 'Error: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<String> _getEnabledChannels() {
    final channels = <String>[];
    for (final contact in _contacts) {
      if (contact.isEnabled) {
        switch (contact.type) {
          case ContactType.sms:
            if (!channels.contains('SMS')) channels.add('SMS');
            break;
          case ContactType.whatsapp:
            if (!channels.contains('WA')) channels.add('WA');
            break;
          case ContactType.call:
            if (!channels.contains('CALL')) channels.add('CALL');
            break;
        }
      }
    }
    return channels;
  }

  // Settings management
  void updateContacts(List<Contact> contacts) {
    _contacts = contacts;
    notifyListeners();
  }

  void updateMessageTemplate(String template) {
    _messageTemplate = template;
    notifyListeners();
  }

  void updateEnableShake(bool enabled) {
    _enableShake = enabled;
    notifyListeners();
  }

  void updateEnableFaceDown(bool enabled) {
    _enableFaceDown = enabled;
    notifyListeners();
  }

  void updateConnectionStatus(bool isConnected) {
    _isConnected = isConnected;
    notifyListeners();
  }

  // History management
  void clearHistory() {
    _history = const SOSHistory(events: []);
    notifyListeners();
  }

  void removeEvent(String eventId) {
    _history = _history.removeEvent(eventId);
    notifyListeners();
  }

  // Dispose
  @override
  void dispose() {
    _sensorService.dispose();
    super.dispose();
  }
}

