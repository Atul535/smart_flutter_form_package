import 'package:flutter/material.dart';

/// The type of data the field is expected to hold.
enum SmartFieldType { email, password, text }

/// A configuration object for a field inside the SmartForm.
class SmartField {
  /// The controller for the text field.
  final TextEditingController controller;
  
  /// The hint text to display.
  final String hintText;
  
  /// The type of field, used for automatic validation and keyboard type.
  final SmartFieldType type;
  
  /// Whether this field is required to be filled out.
  final bool isRequired;
  
  /// An optional custom validator to run after the built-in validation.
  final String? Function(String?)? customValidator;

  /// Optional custom input decoration to override the default.
  final InputDecoration? decoration;
  
  /// If true, bypasses the package's built-in email regex and password length checks.
  /// This allows you to solely rely on your [customValidator] while keeping the UI benefits 
  /// (like the password eye toggle or email keyboard). The [isRequired] check still runs.
  final bool disableBuiltInValidation;

  /// Creates a pre-configured Email field with automatic email validation.
  const SmartField.email({
    required this.controller,
    this.hintText = 'Email address',
    this.isRequired = true,
    this.disableBuiltInValidation = false,
    this.customValidator,
    this.decoration,
  }) : type = SmartFieldType.email;

  /// Creates a pre-configured Password field that obscures text automatically.
  const SmartField.password({
    required this.controller,
    this.hintText = 'Password',
    this.isRequired = true,
    this.disableBuiltInValidation = false,
    this.customValidator,
    this.decoration,
  }) : type = SmartFieldType.password;

  /// Creates a generic text field.
  const SmartField.text({
    required this.controller,
    required this.hintText,
    this.isRequired = true,
    this.disableBuiltInValidation = false,
    this.customValidator,
    this.decoration,
  }) : type = SmartFieldType.text;
}
