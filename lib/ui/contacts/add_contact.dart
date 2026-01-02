import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../../models/contact.dart';
import '../../services/emergency_contact_service.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  bool _isDarkMode = false;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _relationController = TextEditingController();

  ContactType _selectedType = ContactType.call;
  bool _isPrimary = false;

  // For editing existing contact
  Contact? _editingContact;
  final EmergencyContactService _contactService = EmergencyContactService();

  @override
  void initState() {
    super.initState();
    // Check if we're editing an existing contact
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Contact) {
        _editingContact = args;
        _populateFields();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationController.dispose();
    super.dispose();
  }

  void _populateFields() {
    if (_editingContact != null) {
      _nameController.text = _editingContact!.name;
      _phoneController.text = _editingContact!.phoneNumber;
      _relationController.text = _editingContact!.relation;
      _selectedType = _editingContact!.type;
      _isPrimary = _editingContact!.isPrimary;
    }
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters for validation
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    if (digitsOnly.length > 15) {
      return 'Phone number is too long';
    }

    return null;
  }

  String? _validateRelation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Relation is required';
    }
    return null;
  }

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final contact = Contact(
        id: _editingContact?.id ?? '',
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        type: _selectedType,
        isEnabled: true,
        isPrimary: _isPrimary,
        relation: _relationController.text.trim(),
      );

      // Save to Firestore
      if (_editingContact != null) {
        // Update existing contact
        await _contactService.updateEmergencyContact(contact);
      } else {
        // Add new contact
        await _contactService.addEmergencyContact(contact);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editingContact != null
                ? 'Contact updated successfully'
                : 'Contact added successfully'),
            backgroundColor: AppColors.successGreen,
          ),
        );
      }
    } on EmergencyContactException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.primaryRed,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving contact: ${e.toString()}'),
            backgroundColor: AppColors.primaryRed,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _syncWithPhoneContacts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate syncing with phone contacts
      await Future.delayed(const Duration(seconds: 2));

      // TODO: Implement actual phone contacts sync
      // final contacts = await ContactsService.getContacts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phone contacts synced successfully'),
            backgroundColor: AppColors.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error syncing contacts: $e'),
            backgroundColor: AppColors.primaryRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
          title: _editingContact != null ? 'Edit Contact' : 'Add Contact',
          isDarkMode: _isDarkMode,
          onThemeToggle: _toggleTheme,
        ),
        body: Container(
          decoration: BoxDecoration(
            color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Contact Type Selection
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contact Type',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _isDarkMode
                                  ? AppColors.lightGrey
                                  : AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: ContactType.values.map((type) {
                              final isSelected = _selectedType == type;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedType = type;
                                    });
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? _getContactTypeColor(type)
                                              .withValues(alpha: 0.1)
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? _getContactTypeColor(type)
                                            : Colors.grey.shade300,
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          _getContactTypeIcon(type),
                                          color: isSelected
                                              ? _getContactTypeColor(type)
                                              : Colors.grey.shade600,
                                          size: 24,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          type
                                              .toString()
                                              .split('.')
                                              .last
                                              .toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? _getContactTypeColor(type)
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Name Field
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Enter contact name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateName,
                    textCapitalization: TextCapitalization.words,
                  ),

                  const SizedBox(height: 16),

                  // Phone Number Field
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\-\s\(\)]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      hintText: '+1 (555) 123-4567',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validatePhone,
                  ),

                  const SizedBox(height: 16),

                  // Relation Field
                  TextFormField(
                    controller: _relationController,
                    decoration: const InputDecoration(
                      labelText: 'Relation',
                      hintText: 'e.g., Doctor, Family, Friend',
                      prefixIcon: Icon(Icons.people_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateRelation,
                    textCapitalization: TextCapitalization.words,
                  ),

                  const SizedBox(height: 16),

                  // Primary Contact Toggle
                  Card(
                    child: SwitchListTile(
                      title: const Text('Set as Primary Contact'),
                      subtitle: const Text(
                          'This contact will be highlighted and contacted first'),
                      value: _isPrimary,
                      onChanged: (value) {
                        setState(() {
                          _isPrimary = value;
                        });
                      },
                      activeThumbColor: AppColors.primaryBlue,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Sync with Phone Contacts Button
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _syncWithPhoneContacts,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync),
                    label: Text(
                        _isLoading ? 'Syncing...' : 'Sync with Phone Contacts'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      side: const BorderSide(color: AppColors.primaryBlue),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Save Button
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveContact,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.white),
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isLoading
                        ? 'Saving...'
                        : (_editingContact != null
                            ? 'Update Contact'
                            : 'Save Contact')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Cancel Button
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
