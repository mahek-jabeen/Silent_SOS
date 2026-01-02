import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../../models/contact.dart';
import '../../services/emergency_contact_service.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  bool _isDarkMode = false;
  final EmergencyContactService _contactService = EmergencyContactService();

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _callContact(Contact contact) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: contact.phoneNumber);

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showErrorSnackBar('Could not make phone call');
      }
    } catch (e) {
      _showErrorSnackBar('Error making phone call: $e');
    }
  }

  void _sendSMS(Contact contact) async {
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: contact.phoneNumber,
      query: 'body=Emergency SOS Alert - I need help immediately!',
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        _showErrorSnackBar('Could not send SMS');
      }
    } catch (e) {
      _showErrorSnackBar('Error sending SMS: $e');
    }
  }

  void _openWhatsApp(Contact contact) async {
    final String message =
        Uri.encodeComponent('Emergency SOS Alert - I need help immediately!');
    final Uri whatsappUri = Uri.parse(
        'https://wa.me/${contact.phoneNumber.replaceAll(RegExp(r'[^\d]'), '')}?text=$message');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackBar('WhatsApp not installed');
      }
    } catch (e) {
      _showErrorSnackBar('Error opening WhatsApp: $e');
    }
  }

  Future<void> _editContact(Contact contact) async {
    Navigator.pushNamed(
      context,
      '/add_contact',
      arguments: contact,
    );
  }

  Future<void> _deleteContact(Contact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryRed,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _contactService.deleteEmergencyContact(contact.id);
        if (mounted) {
          _showSuccessSnackBar('Contact deleted successfully');
        }
      } on EmergencyContactException catch (e) {
        if (mounted) {
          _showErrorSnackBar(e.message);
        }
      } catch (e) {
        if (mounted) {
          _showErrorSnackBar('Failed to delete contact: ${e.toString()}');
        }
      }
    }
  }

  Future<void> _setPrimaryContact(Contact contact) async {
    try {
      await _contactService.setPrimaryContact(contact.id);
      if (mounted) {
        _showSuccessSnackBar('${contact.name} set as primary contact');
      }
    } on EmergencyContactException catch (e) {
      if (mounted) {
        _showErrorSnackBar(e.message);
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to set primary contact: ${e.toString()}');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primaryRed,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.successGreen,
      ),
    );
  }

  IconData _getContactTypeIcon(ContactType type) {
    switch (type) {
      case ContactType.sms:
        return Icons.sms_outlined;
      case ContactType.whatsapp:
        return Icons.chat_outlined;
      case ContactType.call:
        return Icons.phone_outlined;
    }
  }

  Color _getContactTypeColor(ContactType type) {
    switch (type) {
      case ContactType.sms:
        return Colors.blue;
      case ContactType.whatsapp:
        return Colors.green;
      case ContactType.call:
        return AppColors.primaryBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? AppThemeV2.dark() : AppThemeV2.light(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Emergency Contacts',
          isDarkMode: _isDarkMode,
          onThemeToggle: _toggleTheme,
        ),
        body: Container(
          decoration: BoxDecoration(
            color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          ),
          child: StreamBuilder<List<Contact>>(
            stream: _contactService.getEmergencyContactsStream(),
            builder: (context, snapshot) {
              // Handle loading state
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              // Handle error state
              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              // Handle data state
              final contacts = snapshot.data ?? [];
              final primaryContacts =
                  contacts.where((c) => c.isPrimary).toList();
              final primaryContact =
                  primaryContacts.isNotEmpty ? primaryContacts.first : null;
              final otherContacts =
                  contacts.where((c) => !c.isPrimary).toList();

              return Column(
                children: [
                  // Primary Contact Section
                  if (primaryContact != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Primary Contact',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildPrimaryContactCard(primaryContact),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                  ],

                  // All Contacts Section
                  Expanded(
                    child: contacts.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: otherContacts.length,
                            itemBuilder: (context, index) {
                              final contact = otherContacts[index];
                              return _buildContactCard(contact);
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(context, '/add_contact');
          },
          backgroundColor: AppColors.primaryBlue,
          child: const Icon(Icons.add, color: AppColors.white),
        ),
      ),
    );
  }

  Widget _buildPrimaryContactCard(Contact contact) {
    return Card(
      elevation: 4,
      color: AppColors.primaryBlue.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.primaryBlue, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primaryBlue,
              child: Text(
                contact.name[0].toUpperCase(),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'PRIMARY',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.phoneNumber,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.relation,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            _buildActionButtons(contact, isPrimary: true),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(Contact contact) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: _getContactTypeColor(contact.type),
              child: Text(
                contact.name[0].toUpperCase(),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.phoneNumber,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        _getContactTypeIcon(contact.type),
                        size: 16,
                        color: _getContactTypeColor(contact.type),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        contact.relation,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _buildActionButtons(contact),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Contact contact, {bool isPrimary = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Call Button
        IconButton(
          onPressed: () => _callContact(contact),
          icon: const Icon(Icons.phone),
          color: AppColors.successGreen,
          tooltip: 'Call',
        ),

        // SMS/WhatsApp Button
        IconButton(
          onPressed: () {
            if (contact.type == ContactType.whatsapp) {
              _openWhatsApp(contact);
            } else {
              _sendSMS(contact);
            }
          },
          icon: Icon(_getContactTypeIcon(contact.type)),
          color: _getContactTypeColor(contact.type),
          tooltip: contact.type == ContactType.whatsapp ? 'WhatsApp' : 'SMS',
        ),

        // More Options Menu
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _editContact(contact);
                break;
              case 'primary':
                if (!isPrimary) _setPrimaryContact(contact);
                break;
              case 'delete':
                _deleteContact(contact);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            if (!isPrimary)
              const PopupMenuItem(
                value: 'primary',
                child: Row(
                  children: [
                    Icon(Icons.star, size: 20),
                    SizedBox(width: 8),
                    Text('Set as Primary'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          child: const Icon(Icons.more_vert),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.contacts_outlined,
              size: 80,
              color: _isDarkMode
                  ? AppColors.lightGrey.withValues(alpha: 0.3)
                  : AppColors.textDark.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'No Emergency Contacts',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _isDarkMode ? AppColors.lightGrey : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add emergency contacts to get help quickly in case of emergency.',
              style: TextStyle(
                fontSize: 16,
                color: _isDarkMode
                    ? AppColors.lightGrey.withValues(alpha: 0.7)
                    : AppColors.textDark.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/add_contact');
              },
              icon: const Icon(Icons.add),
              label: const Text('Add First Contact'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.primaryRed,
            ),
            const SizedBox(height: 24),
            Text(
              'Error Loading Contacts',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _isDarkMode ? AppColors.lightGrey : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              error,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.primaryRed,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Stream will automatically retry on rebuild
                setState(() {});
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
