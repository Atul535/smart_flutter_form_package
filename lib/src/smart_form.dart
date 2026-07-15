import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'smart_field.dart';

/// A curve that creates a shaking effect.
class _ShakeCurve extends Curve {
  const _ShakeCurve();

  @override
  double transformInternal(double t) {
    return math.sin(t * math.pi * 3);
  }
}

/// An animated form that automatically handles validation, shaking on error,
/// and transitioning colors on success.
class SmartForm extends StatefulWidget {
  /// The list of pre-configured fields to display in the form.
  final List<SmartField> fields;

  /// The text shown on the submit button.
  final String buttonText;

  /// The callback when the submit button is pressed and all fields are valid.
  /// It should return `true` if the submission was successful, and `false` otherwise.
  final Future<bool> Function() onSubmit;

  /// The color of the form border on success.
  final Color successColor;

  /// The color of the form border on error.
  final Color errorColor;
  
  /// The default color of the form border.
  final Color defaultColor;
  
  /// Optional custom decoration for the outer container. The border color will still animate over it.
  final BoxDecoration? containerDecoration;
  
  /// Optional padding for the inner container.
  final EdgeInsetsGeometry? padding;
  
  /// Optional fixed width for the form.
  final double? width;
  
  /// Optional maximum width for the form. Defaults to 400 if width is not provided.
  final double? maxWidth;
  
  /// Optional custom style for the submit button.
  final ButtonStyle? buttonStyle;

  const SmartForm({
    super.key,
    required this.fields,
    required this.buttonText,
    required this.onSubmit,
    this.successColor = Colors.green,
    this.errorColor = Colors.red,
    this.defaultColor = Colors.grey,
    this.containerDecoration,
    this.padding,
    this.width,
    this.maxWidth = 400,
    this.buttonStyle,
  });

  @override
  State<SmartForm> createState() => _SmartFormState();
}

class _SmartFormState extends State<SmartForm>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;
  
  late final AnimationController _successController;
  late Animation<Color?> _colorAnimation;

  bool _isLoading = false;
  bool _isSuccess = false;
  
  final Map<int, bool> _obscuredFields = {};

  @override
  void initState() {
    super.initState();

    // Setup Shake Animation
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 15.0).animate(
      CurvedAnimation(parent: _shakeController, curve: const _ShakeCurve()),
    );

    // Setup Success Animation
    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _colorAnimation = ColorTween(
      begin: widget.defaultColor,
      end: widget.successColor,
    ).animate(_successController);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _successController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_isLoading || _isSuccess) return;

    // Trigger error animation if pre-validation fails
    if (!_formKey.currentState!.validate()) {
      _triggerError();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // We reset the colors to default in case of previous errors
    _successController.value = 0.0;
    _colorAnimation = ColorTween(
      begin: widget.defaultColor,
      end: widget.successColor,
    ).animate(_successController);

    final bool success = await widget.onSubmit();

    setState(() {
      _isLoading = false;
    });

    if (success) {
      setState(() {
        _isSuccess = true;
      });
      _successController.forward();
    } else {
      _triggerError();
    }
  }

  void _triggerError() {
    _colorAnimation = ColorTween(
      begin: widget.defaultColor,
      end: widget.errorColor,
    ).animate(_successController);
    
    _successController.forward().then((_) {
      _successController.reverse();
    });
    _shakeController.forward(from: 0.0);
  }

  String? _validateField(SmartField field, String? value) {
    if (field.isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    
    if (value != null && value.isNotEmpty && !field.disableBuiltInValidation) {
      if (field.type == SmartFieldType.email) {
        final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
        if (!emailRegex.hasMatch(value)) {
          return 'Please enter a valid email address';
        }
      }
      if (field.type == SmartFieldType.password) {
        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }
      }
    }
    
    if (field.customValidator != null) {
      return field.customValidator!(value);
    }
    
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_shakeAnimation, _successController]),
      builder: (context, child) {
        Widget formContainer = Container(
          width: widget.width,
          constraints: widget.width == null && widget.maxWidth != null 
              ? BoxConstraints(maxWidth: widget.maxWidth!) 
              : null,
          decoration: (widget.containerDecoration ?? BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).cardColor,
            )).copyWith(
              border: Border.all(
                color: _colorAnimation.value ?? widget.defaultColor,
                width: 2,
              ),
            ),
            padding: widget.padding ?? const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...widget.fields.asMap().entries.map((entry) {
                    final index = entry.key;
                    final field = entry.value;
                    
                    bool isObscured = false;
                    if (field.type == SmartFieldType.password) {
                      isObscured = _obscuredFields[index] ?? true;
                    }
                    
                    Widget? suffixIcon = field.decoration?.suffixIcon;
                    if (field.type == SmartFieldType.password) {
                      suffixIcon = IconButton(
                        icon: Icon(isObscured ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                        onPressed: () {
                          setState(() {
                            _obscuredFields[index] = !isObscured;
                          });
                        },
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: TextFormField(
                        controller: field.controller,
                        enabled: !_isLoading && !_isSuccess,
                        obscureText: isObscured,
                        keyboardType: field.type == SmartFieldType.email 
                            ? TextInputType.emailAddress 
                            : TextInputType.text,
                        decoration: (field.decoration ?? InputDecoration(
                          hintText: field.hintText,
                          border: const OutlineInputBorder(),
                        )).copyWith(
                          enabled: !_isLoading && !_isSuccess,
                          suffixIcon: suffixIcon,
                        ),
                        validator: (val) => _validateField(field, val),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  _buildActionWidget(),
                ],
              ),
            ),
          );

        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: formContainer,
        );
      },
    );
  }

  Widget _buildActionWidget() {
    Widget child;
    if (_isSuccess) {
      child = Icon(
        Icons.check_circle,
        color: widget.successColor,
        size: 48,
        key: const ValueKey('success'),
      );
    } else if (_isLoading) {
      child = const SizedBox(
        width: 32,
        height: 32,
        key: ValueKey('loading'),
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else {
      child = ElevatedButton(
        key: const ValueKey('button'),
        onPressed: _handleSubmit,
        style: widget.buttonStyle ?? ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          widget.buttonText, 
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(scale: animation, child: child);
      },
      child: child,
    );
  }
}
