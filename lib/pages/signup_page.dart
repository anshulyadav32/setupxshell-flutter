import 'package:flutter/material.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/firebase_service.dart';
import '../utils/responsive_utils.dart';
import '../widgets/responsive_layout.dart';
import 'otp_verification_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+1';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _errorMessage = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _signUpWithEmail() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill in all fields';
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Passwords do not match';
      });
      return;
    }

    if (_passwordController.text.length < 6) {
      setState(() {
        _errorMessage = 'Password must be at least 6 characters';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final user = await FirebaseService.createUserWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (user != null) {
        // Send email verification
        await FirebaseService.sendEmailVerification();

        // Save user data to Firestore
        await FirebaseService.addDocument('users', {
          'uid': user.user!.uid,
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _selectedCountryCode + _phoneController.text,
          'emailVerified': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Save to Realtime Database
        await FirebaseService.writeToRealtimeDatabase(
          'users/${user.user!.uid}',
          {
            'name': _nameController.text.trim(),
            'email': _emailController.text.trim(),
            'phone': _selectedCountryCode + _phoneController.text,
            'emailVerified': false,
            'createdAt': ServerValue.timestamp,
          },
        );

        // Show verification dialog
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
            title: const Text('Verify Your Email'),
            content: Text(
              'A verification email has been sent to ${_emailController.text.trim()}. Please check your email and click the verification link to complete your registration.',
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await FirebaseService.sendEmailVerification();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Verification email resent!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                child: const Text('Resend Email'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacementNamed('/home');
                },
                child: const Text('Continue'),
              ),
            ],
          ),
        );
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to create account';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Sign up failed: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signUpWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final user = await FirebaseService.signInWithGoogle();
      if (user != null) {
        // Save user data to Firestore
        await FirebaseService.addDocument('users', {
          'uid': user.user!.uid,
          'name': user.user!.displayName ?? 'Google User',
          'email': user.user!.email,
          'photoURL': user.user!.photoURL,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Save to Realtime Database
        await FirebaseService.writeToRealtimeDatabase(
          'users/${user.user!.uid}',
          {
            'name': user.user!.displayName ?? 'Google User',
            'email': user.user!.email,
            'photoURL': user.user!.photoURL,
            'createdAt': ServerValue.timestamp,
          },
        );

        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } else {
        setState(() {
          _errorMessage = 'Google sign up cancelled';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Google sign up failed: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendPhoneOTP() async {
    if (_phoneController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter phone number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      String fullPhoneNumber = _selectedCountryCode + _phoneController.text;
      await FirebaseService.sendOTP(fullPhoneNumber);
      
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => OTPVerificationPage(
              phoneNumber: fullPhoneNumber,
              isSignUp: true,
              userName: _nameController.text.trim(),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to send OTP: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveAppBar(
        title: 'Sign Up',
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF6366F1).withOpacity(0.1),
              const Color(0xFF8B5CF6).withOpacity(0.1),
              const Color(0xFFEC4899).withOpacity(0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: ResponsiveLayout(
            mobile: _buildMobileLayout(context),
            tablet: _buildTabletLayout(context),
            desktop: _buildDesktopLayout(context),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: ResponsiveUtils.getResponsivePadding(context),
      child: ResponsiveContainer(
        child: ResponsiveCard(
          child: _buildSignupForm(context),
        ),
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: ResponsiveUtils.getResponsivePadding(context),
        child: ResponsiveContainer(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
          child: ResponsiveCard(
            child: _buildSignupForm(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: ResponsiveUtils.getResponsivePadding(context),
        child: ResponsiveContainer(
          maxWidth: MediaQuery.of(context).size.width * 0.5,
          child: ResponsiveCard(
            child: _buildSignupForm(context),
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
        // Logo and Title
        Container(
          padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 20)),
          decoration: BoxDecoration(
            color: const Color(0xFF6366F1).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person_add,
            size: ResponsiveUtils.getResponsiveIconSize(context, 60),
            color: const Color(0xFF6366F1),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 32)),
        ResponsiveText(
          'Create Account',
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 32),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1F2937),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 8)),
        ResponsiveText(
          'Sign up to get started',
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
            color: const Color(0xFF6B7280),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 40)),

        // Error Message
        if (_errorMessage.isNotEmpty)
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 16)),
            margin: EdgeInsets.only(bottom: ResponsiveUtils.getResponsiveSpacing(context, 24)),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 12)),
                Expanded(
                  child: ResponsiveText(
                    _errorMessage,
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Name Field
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(Icons.person_outline),
            hintText: 'Enter your full name',
            contentPadding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16),
              vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

        // Email Field
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email_outlined),
            hintText: 'Enter your email',
            contentPadding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16),
              vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

        // Password Field
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: Icon(Icons.lock_outline),
            hintText: 'Enter your password',
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey.shade600,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16),
              vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

        // Confirm Password Field
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          decoration: InputDecoration(
            labelText: 'Confirm Password',
            prefixIcon: Icon(Icons.lock_outline),
            hintText: 'Confirm your password',
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey.shade600,
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16),
              vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 32)),

        // Sign Up Button
        ResponsiveButton(
          onPressed: _isLoading ? null : _signUpWithEmail,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : ResponsiveText(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

        // Divider
        Row(
          children: [
            Expanded(
              child: Divider(
                color: Colors.grey.shade300,
                thickness: 1,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16)),
              child: ResponsiveText(
                'OR',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: Colors.grey.shade300,
                thickness: 1,
              ),
            ),
          ],
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

        // Google Sign Up Button
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _signUpWithGoogle,
          icon: Icon(Icons.g_mobiledata, color: Colors.red, size: 20),
          label: ResponsiveText(
            'Continue with Google',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(
              vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
            ),
            side: BorderSide(color: Colors.grey.shade300),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

        // Phone Number Section
        ResponsiveText(
          'Or sign up with phone number',
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

        // Phone Number Field
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CountryCodePicker(
                onChanged: (country) {
                  setState(() {
                    _selectedCountryCode = country.dialCode!;
                  });
                },
                initialSelection: 'US',
                favorite: const ['+1', 'US'],
                showCountryOnly: false,
                showOnlyCountryWhenClosed: false,
                alignLeft: false,
                padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.getResponsiveSpacing(context, 12)),
              ),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: 'Phone Number',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16),
                      vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

        // Send OTP Button
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _sendPhoneOTP,
          icon: Icon(Icons.sms, size: 20),
          label: ResponsiveText('Send OTP'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              vertical: ResponsiveUtils.getResponsiveSpacing(context, 16),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 32)),

        // Sign In Link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ResponsiveText(
              "Already have an account? ",
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: ResponsiveText(
                'Sign In',
                style: TextStyle(
                  color: const Color(0xFF6366F1),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
