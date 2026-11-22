
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../trade/ui/widgets/text_field/trade_text_field.dart';
import '../data/model/contact_us_model.dart';
import '../data/provider/contact_us_provider.dart';

class ContactUsScreen extends ConsumerStatefulWidget {
  const ContactUsScreen({super.key});

  @override
  ConsumerState<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends ConsumerState<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  bool get _dark =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }


  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
        .hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? _phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (!RegExp(r'^[+\d][\d\s().-]{5,29}$')
        .hasMatch(value.trim())) {
      return 'Enter a valid phone number';
    }

    return null;
  }


  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final request = ContactUsRequestModel(
      fullName: _nameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      subject: _subjectController.text,
      message: _messageController.text,
    );

    try {
      final response = await ref
          .read(contactUsProvider.notifier)
          .submitMessage(request);

      if (!mounted) return;

      if (response.success) {
        _formKey.currentState!.reset();

        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _subjectController.clear();
        _messageController.clear();

        ref.read(contactUsProvider.notifier).reset();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(contactUsProvider);
    final isLoading = submitState.isLoading;

    final background = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = _dark ? Colors.white : Colors.black87;
    final mutedColor = _dark ? Colors.white60 : Colors.black54;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Contact Us'),
        centerTitle: false,
        backgroundColor: background,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Column(
                  children: [
                    // Glowing chat bubbles
                    SizedBox(
                      height: 100,
                      width: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 75,
                            width: 75,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.35),
                                  blurRadius: 35,
                                  spreadRadius: 8,
                                ),
                              ],
                            ),
                          ),

                          Positioned(
                            left: 12,
                            top: 8,
                            child: Icon(
                              Icons.chat_bubble_rounded,
                              size: 75,
                              color:  Colors.blue,
                              shadows: [
                                Shadow(
                                  color: Colors.blue.withOpacity(0.8),
                                  blurRadius: 22,
                                ),
                              ],
                            ),
                          ),

                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Icon(
                              Icons.chat_bubble_rounded,
                              size: 55,
                              color:  Colors.blue,
                              shadows: [
                                Shadow(
                                  color: Colors.blue.withOpacity(0.8),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                          ),

                          const Positioned(
                            left: 37,
                            top: 35,
                            child: Row(
                              children: [
                                _ChatDot(),
                                SizedBox(width: 7),
                                _ChatDot(),
                                SizedBox(width: 7),
                                _ChatDot(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),


                    Text(
                      'Tell us what you need help with.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                      ),
                    ),
                  ],
                )
,

                const SizedBox(height: 28),

                Text(
                  'Send us a message',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Fill in the details below.',
                  style: TextStyle(
                    fontSize: 13,
                    color: mutedColor,
                  ),
                ),

                const SizedBox(height: 22),

                _fieldLabel('Full Name', textColor),
                const SizedBox(height: 8),
                AppTextField(
                  height: 54,
                  dark: _dark,
                  controller: _nameController,
                  hintText: 'Enter your full name',
                  keyboardType: TextInputType.name,
                  validator: (value) {
                    if (value != null && value.trim().length > 150) {
                      return 'Name cannot exceed 150 characters';
                    }
                    return null;
                  },
                  onChanged: (_) {},
                ),

                const SizedBox(height: 20),

                _fieldLabel('Email Address', textColor),
                const SizedBox(height: 8),
                AppTextField(
                  height: 54,
                  dark: _dark,
                  controller: _emailController,
                  hintText: 'Enter your email address',
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                  onChanged: (_) {},
                ),

                const SizedBox(height: 20),

                _fieldLabel('Phone Number', textColor),
                const SizedBox(height: 8),
                AppTextField(
                  height: 54,
                  dark: _dark,
                  controller: _phoneController,
                  hintText: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                  validator: _phoneValidator,
                  onChanged: (_) {},
                ),

                const SizedBox(height: 20),

                _fieldLabel('Subject', textColor),
                const SizedBox(height: 8),
                AppTextField(
                  height: 54,
                  dark: _dark,
                  controller: _subjectController,
                  hintText: 'What is this regarding?',
                  keyboardType: TextInputType.text,
                  validator: (value) {
                    if (value != null && value.trim().length > 200) {
                      return 'Subject cannot exceed 200 characters';
                    }
                    return null;
                  },
                  onChanged: (_) {},
                ),

                const SizedBox(height: 20),

                _fieldLabel('Message', textColor),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _messageController,
                  maxLines: 6,
                  maxLength: 10000,
                  keyboardType: TextInputType.multiline,
                  validator: (value) {
                    if (value != null && value.trim().length > 10000) {
                      return 'Message cannot exceed 10000 characters';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'Write your message here...',
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: _dark
                            ? Colors.white24
                            : Colors.grey.withOpacity(0.4),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.blue,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.blue.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send_rounded, size: 18),
                        SizedBox(width: 10),
                        Text(
                          'Send Message',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label, Color color) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}


class _ChatDot extends StatelessWidget {
  const _ChatDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      width: 10,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}

