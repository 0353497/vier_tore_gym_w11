import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MembershipPage extends StatefulWidget {
  const MembershipPage({super.key, required this.username});
  final String username;
  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  final DateFormat _displayDateFormat = DateFormat('MMMM d, yyyy');
  String _initialFirstName = '';
  String _initialLastName = '';
  String _initialDate = '';
  bool _hasChanges = false;
  bool _isLoading = true;
  bool _showValidationErrors = false;
  late final dynamic jsonData;
  late final dynamic subscriptions;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(_updateHasChanges);
    lastNameController.addListener(_updateHasChanges);
    dateController.addListener(_updateHasChanges);
    _loadMemberDetails();
  }

  @override
  void dispose() {
    usernameController.dispose();
    lastNameController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _loadMemberDetails() async {
    try {
      final String rawJson = await rootBundle.loadString(
        'assets/data/Data.json',
      );
      final Map<String, dynamic> data =
          jsonDecode(rawJson) as Map<String, dynamic>;
      subscriptions = data["subscription_types"];
      final Map<String, dynamic> users =
          (data['users'] as Map<String, dynamic>? ?? <String, dynamic>{});
      final String usernameKey = widget.username.trim();
      final Map<String, dynamic>? userData =
          (users[usernameKey] ?? users[usernameKey.toLowerCase()])
              as Map<String, dynamic>?;
      jsonData = userData;
      if (userData == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load member details.')),
          );
        }
      } else {
        final String firstName = (userData['first_name'] as String? ?? '')
            .trim();
        final String lastName = (userData['last_name'] as String? ?? '').trim();
        final String rawDate = (userData['date_of_birth'] as String? ?? '')
            .trim();

        final DateTime? parsedDate = DateTime.tryParse(rawDate);
        final String formattedDate = parsedDate == null
            ? ''
            : _displayDateFormat.format(parsedDate);

        _initialFirstName = firstName;
        _initialLastName = lastName;
        _initialDate = formattedDate;

        usernameController.text = _initialFirstName;
        lastNameController.text = _initialLastName;
        dateController.text = _initialDate;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load member details.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasChanges = false;
        });
      }
    }
  }

  void _updateHasChanges() {
    final bool changed =
        usernameController.text.trim() != _initialFirstName ||
        lastNameController.text.trim() != _initialLastName ||
        dateController.text.trim() != _initialDate;

    if (changed != _hasChanges && mounted) {
      setState(() {
        _hasChanges = changed;
      });
    }
  }

  Future<void> _pickDateOfBirth() async {
    final DateTime now = DateTime.now();
    final DateTime initialDate =
        _tryParseDisplayDate(dateController.text.trim()) ??
        DateTime(now.year - 16, now.month, now.day);

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (selectedDate != null) {
      dateController.text = _displayDateFormat.format(selectedDate);
    }
  }

  DateTime? _tryParseDisplayDate(String value) {
    if (value.isEmpty) {
      return null;
    }

    try {
      return _displayDateFormat.parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  String? _validateName(String? value, String fieldName) {
    final String text = (value ?? '').trim();

    if (text.isEmpty) {
      return '$fieldName can not be empty';
    }
    if (text.length > 15) {
      return '$fieldName must be at most 15 characters';
    }
    return null;
  }

  String? _validateDateOfBirth(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Date of birth can not be empty';
    }

    final DateTime? dateValue = _tryParseDisplayDate(text);
    if (dateValue == null) {
      return 'Date of birth is not a valid date';
    }

    final DateTime now = DateTime.now();
    int age = now.year - dateValue.year;
    if (now.month < dateValue.month ||
        (now.month == dateValue.month && now.day < dateValue.day)) {
      age -= 1;
    }

    if (age < 16) {
      return 'You must be at least 16 years old';
    }

    return null;
  }

  void _onSave() {
    setState(() {
      _showValidationErrors = true;
    });

    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Your changes were saved.')));

    setState(() {
      _initialFirstName = usernameController.text.trim();
      _initialLastName = lastNameController.text.trim();
      _initialDate = dateController.text.trim();
      _hasChanges = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    var outlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(32),
      borderSide: BorderSide(color: Color(0xff3ea01d), width: 5),
    );
    return Scaffold(
      appBar: AppBar(
        leading: Image.asset("assets/images/Icon.png", width: 50, height: 50),
        title: Text(
          "Membership",
          style: TextStyle(
            color: Color(0xff3ea01d),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 24,
                  children: [
                    Form(
                      key: _formKey,
                      autovalidateMode: _showValidationErrors
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      child: SizedBox(
                        height: Get.height * .36,
                        child: Card(
                          elevation: 8,
                          color: const Color(0xffe1f0e1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              spacing: 12,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Member Details'),
                                    if (_hasChanges)
                                      TextButton(
                                        style: const ButtonStyle(
                                          backgroundColor:
                                              WidgetStatePropertyAll(
                                                Color(0xff3ea01d),
                                              ),
                                          foregroundColor:
                                              WidgetStatePropertyAll(
                                                Colors.white,
                                              ),
                                        ),
                                        onPressed: _onSave,
                                        child: const Text('Save'),
                                      ),
                                  ],
                                ),
                                TextFormField(
                                  controller: usernameController,
                                  validator: (value) =>
                                      _validateName(value, 'First name'),
                                  decoration: InputDecoration(
                                    fillColor: Colors.white,
                                    label: OwnLabel(text: "username"),
                                    alignLabelWithHint: true,
                                    enabledBorder: outlineInputBorder,
                                    focusedErrorBorder: outlineInputBorder,
                                    border: outlineInputBorder,
                                    filled: true,
                                    hintStyle: TextStyle(color: Colors.grey),
                                    hintText: 'First name',
                                    prefixIcon: const Icon(
                                      Icons.person,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                TextFormField(
                                  controller: lastNameController,
                                  validator: (value) =>
                                      _validateName(value, 'Last name'),
                                  decoration: InputDecoration(
                                    label: OwnLabel(text: "Last name"),
                                    alignLabelWithHint: true,
                                    fillColor: Colors.white,
                                    enabledBorder: outlineInputBorder,
                                    focusedErrorBorder: outlineInputBorder,
                                    border: outlineInputBorder,
                                    filled: true,
                                    hintStyle: TextStyle(color: Colors.grey),
                                    hintText: 'Last name',
                                    prefixIcon: const Icon(
                                      Icons.person,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                TextFormField(
                                  readOnly: true,
                                  controller: dateController,
                                  onTap: _pickDateOfBirth,
                                  validator: _validateDateOfBirth,
                                  decoration: InputDecoration(
                                    fillColor: Colors.white,
                                    enabledBorder: outlineInputBorder,
                                    focusedErrorBorder: outlineInputBorder,
                                    border: outlineInputBorder,
                                    filled: true,
                                    label: OwnLabel(text: 'Date of birth'),
                                    alignLabelWithHint: true,
                                    hintStyle: TextStyle(color: Colors.grey),
                                    prefixIcon: const Icon(
                                      Icons.event,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: Get.height * .3,
                      width: double.maxFinite,
                      child: Card(
                        elevation: 8,
                        color: const Color(0xffe1f0e1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text(
                                "Subscription Details",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                jsonData["subscription"]["type"] +
                                    " subscription",
                              ),
                              Text(
                                "Expires on: ${DateFormat("MMMM d, yyyy").format(DateTime.parse(jsonData["subscription"]["expiration_date"]))}",
                              ),
                              Text("${getSubscription()} €/month"),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  String getSubscription() {
    return subscriptions[jsonData["subscription"]["type"]]["monthly_price_eur"];
  }
}

class OwnLabel extends StatelessWidget {
  const OwnLabel({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: 1.2,
      child: Transform.scale(
        scaleY: .6,
        child: Container(
          clipBehavior: Clip.none,
          color: Color(0xff3ea01d),
          child: Transform.scale(
            scaleY: 2,
            child: Transform.translate(
              offset: Offset(0, 10),
              child: Text(text, style: TextStyle(fontSize: 10)),
            ),
          ),
        ),
      ),
    );
  }
}
