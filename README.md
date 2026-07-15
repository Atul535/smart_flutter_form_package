# Smart Flutter Form

A highly customizable, intelligent, and animated form widget for Flutter.

`smart_flutter_form` provides a beautiful `SmartForm` wrapper that automatically handles loading states, success animations, and error-shaking animations out of the box. It comes with pre-configured fields (`SmartField.email`, `SmartField.password`, and `SmartField.text`) that handle built-in validation, so you never have to write regex or password length checks manually again.

## Features

- ✨ **Automatic Animations**: Shakes on error, shows a loading spinner during submission, and transitions to a success checkmark when complete.
- 🧠 **Smart Validation**: Built-in regex for emails and length checks for passwords. 
- 👁️ **Password Visibility**: `SmartField.password` automatically includes an interactive eye icon to toggle password visibility.
- 🎨 **Full Theming Support**: Complete control over the form's `BoxDecoration`, `ButtonStyle`, padding, and inner `InputDecoration` to seamlessly match your app's Light or Dark themes.
- 🛠️ **Custom Overrides**: Easily override built-in validations with your own custom logic using `disableBuiltInValidation` and `customValidator`.

## Getting Started

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  smart_flutter_form: ^0.0.1
```

## Usage

Here is a complete, copy-pasteable example of a beautifully themed Login form using `SmartForm`:

```dart
import 'package:flutter/material.dart';
import 'package:smart_flutter_form/smart_flutter_form.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const Scaffold(
        body: Center(
          child: LoginFormExample(),
        ),
      ),
    );
  }
}

class LoginFormExample extends StatefulWidget {
  const LoginFormExample({super.key});

  @override
  State<LoginFormExample> createState() => _LoginFormExampleState();
}

class _LoginFormExampleState extends State<LoginFormExample> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SmartForm(
      // Customize the outer container
      containerDecoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      
      // Customize the submit button
      buttonStyle: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Add your fields
      fields: [
        SmartField.email(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: 'Email Address',
            prefixIcon: const Icon(Icons.email_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SmartField.password(
          controller: _passController,
          // Example of overriding the default 6-character limit to 8
          disableBuiltInValidation: true,
          customValidator: (value) {
            if (value != null && value.length < 8) {
              return 'App requires 8 characters minimum!';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
      
      buttonText: 'Login',
      
      // Handle the submission
      onSubmit: () async {
        // If you reach here, all fields have successfully passed validation!
        
        // Simulate an API call...
        await Future.delayed(const Duration(seconds: 1));
        
        // Return true to trigger the green checkmark success animation,
        // or return false to trigger the red shaking error animation.
        return true; 
      },
    );
  }
}
```

## Advanced

To adjust the overall maximum width of the form, you can utilize the `maxWidth` property on `SmartForm`, which defaults to 400 pixels to look great on desktop and web environments.
