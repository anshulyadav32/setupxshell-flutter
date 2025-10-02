import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/firebase_service.dart';
import '../utils/responsive_utils.dart';
import '../utils/platform_utils.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/platform_navigation.dart';
import '../widgets/platform_input.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _messageController = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  bool _isEmailVerified = false;

  @override
  void initState() {
    super.initState();
    _checkEmailVerification();
    _loadMessages();
    _listenToMessages();
  }

  Future<void> _checkEmailVerification() async {
    final verified = await FirebaseService.isEmailVerified();
    setState(() {
      _isEmailVerified = verified;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _loadMessages() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final snapshot = await FirebaseService.readFromRealtimeDatabase('messages');
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          _messages = data.entries.map((entry) {
            return {
              'id': entry.key,
              ...Map<String, dynamic>.from(entry.value as Map),
            };
          }).toList();
          _messages.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
        });
      }
    } catch (e) {
      developer.log('Error loading messages: $e', name: 'HomePage');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _listenToMessages() {
    FirebaseService.listenToRealtimeDatabase('messages').listen((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          _messages = data.entries.map((entry) {
            return {
              'id': entry.key,
              ...Map<String, dynamic>.from(entry.value as Map),
            };
          }).toList();
          _messages.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
        });
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final user = FirebaseService.currentUser;
    if (user == null) return;

    try {
      await FirebaseService.writeToRealtimeDatabase(
        'messages/${DateTime.now().millisecondsSinceEpoch}',
        {
          'text': _messageController.text.trim(),
          'userId': user.uid,
          'userEmail': user.email ?? 'Anonymous',
          'timestamp': ServerValue.timestamp,
        },
      );

      _messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send message: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await FirebaseService.signOut();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign out failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Unknown time';
    
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp as int);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown time';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService.currentUser;

    return PlatformNavigation(
      title: 'SetupXShell',
      actions: [
        IconButton(
          icon: Icon(
            Icons.logout, 
            color: PlatformUtils.platformColor,
            size: ResponsiveUtils.getResponsiveIconSize(context, 24),
          ),
          onPressed: _signOut,
          tooltip: 'Sign Out',
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              PlatformUtils.platformColor.withOpacity(0.05),
            ],
          ),
        ),
        child: ResponsiveLayout(
          mobile: _buildMobileLayout(context),
          tablet: _buildTabletLayout(context),
          desktop: _buildDesktopLayout(context),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        _buildUserInfoCard(context),
        Expanded(child: _buildMessagesSection(context)),
        _buildMessageInput(context),
      ],
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: _buildUserInfoCard(context),
        ),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(child: _buildMessagesSection(context)),
              _buildMessageInput(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: _buildUserInfoCard(context),
        ),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Expanded(child: _buildMessagesSection(context)),
              _buildMessageInput(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfoCard(BuildContext context) {
    final user = FirebaseService.currentUser;
    
    return PlatformCard(
      margin: ResponsiveUtils.getResponsiveMargin(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 12)),
                decoration: BoxDecoration(
                  color: PlatformUtils.platformColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(PlatformUtils.platformBorderRadius),
                ),
                child: Icon(
                  PlatformUtils.platformIcon,
                  color: PlatformUtils.platformColor,
                  size: ResponsiveUtils.getResponsiveIconSize(context, 24),
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResponsiveText(
                      'Welcome!',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getResponsiveFontSize(context, 24),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    ResponsiveText(
                      user?.email ?? 'N/A',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 4)),
                    ResponsiveText(
                      PlatformUtils.platformName,
                      style: TextStyle(
                        color: PlatformUtils.platformColor,
                        fontSize: ResponsiveUtils.getResponsiveFontSize(context, 12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
          
          // Email Verification Status
          if (user?.email != null)
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 12)),
              decoration: BoxDecoration(
                color: _isEmailVerified ? Colors.green.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(PlatformUtils.platformBorderRadius),
                border: Border.all(
                  color: _isEmailVerified ? Colors.green.shade200 : Colors.orange.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isEmailVerified ? Icons.verified : Icons.warning,
                    color: _isEmailVerified ? Colors.green : Colors.orange,
                    size: ResponsiveUtils.getResponsiveIconSize(context, 20),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 12)),
                  Expanded(
                    child: ResponsiveText(
                      _isEmailVerified ? 'Email Verified' : 'Email Not Verified',
                      style: TextStyle(
                        color: _isEmailVerified ? Colors.green.shade700 : Colors.orange.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (!_isEmailVerified)
                    PlatformButton(
                      onPressed: () async {
                        await FirebaseService.sendEmailVerification();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Verification email sent!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                      isPrimary: false,
                      child: ResponsiveText(
                        'Verify',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getResponsiveFontSize(context, 12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
          
          // Firebase Connection Status
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 12)),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(PlatformUtils.platformBorderRadius),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_done, 
                  color: Colors.green, 
                  size: ResponsiveUtils.getResponsiveIconSize(context, 20),
                ),
                SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 12)),
                ResponsiveText(
                  'Firebase Connected',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesSection(BuildContext context) {
    return PlatformCard(
      margin: ResponsiveUtils.getResponsiveMargin(context),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 20)),
            decoration: BoxDecoration(
              color: PlatformUtils.platformColor.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(PlatformUtils.platformBorderRadius),
                topRight: Radius.circular(PlatformUtils.platformBorderRadius),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 8)),
                  decoration: BoxDecoration(
                    color: PlatformUtils.platformColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(PlatformUtils.platformBorderRadius),
                  ),
                  child: Icon(
                    Icons.chat,
                    color: PlatformUtils.platformColor,
                    size: ResponsiveUtils.getResponsiveIconSize(context, 20),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 12)),
                ResponsiveText(
                  'Real-time Messages',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getResponsiveFontSize(context, 18),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: const Color(0xFF6366F1),
                    ),
                  )
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: ResponsiveUtils.getResponsiveIconSize(context, 64),
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                            ResponsiveText(
                              'No messages yet',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getResponsiveFontSize(context, 18),
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 8)),
                            ResponsiveText(
                              'Send your first message below!',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 16)),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final user = FirebaseService.currentUser;
                          final isCurrentUser = message['userId'] == user?.uid;
                          
                          return Container(
                            margin: EdgeInsets.only(bottom: ResponsiveUtils.getResponsiveSpacing(context, 12)),
                            child: Row(
                              mainAxisAlignment: isCurrentUser 
                                  ? MainAxisAlignment.end 
                                  : MainAxisAlignment.start,
                              children: [
                                if (!isCurrentUser) ...[
                                  CircleAvatar(
                                    radius: ResponsiveUtils.getResponsiveSpacing(context, 16),
                                    backgroundColor: Colors.grey.shade300,
                                    child: Text(
                                      (message['userEmail'] ?? 'U')[0].toUpperCase(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: ResponsiveUtils.getResponsiveFontSize(context, 12),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 8)),
                                ],
                                Flexible(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: ResponsiveUtils.getResponsiveSpacing(context, 16),
                                      vertical: ResponsiveUtils.getResponsiveSpacing(context, 12),
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCurrentUser 
                                          ? const Color(0xFF6366F1)
                                          : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ResponsiveText(
                                          message['text'] ?? '',
                                          style: TextStyle(
                                            color: isCurrentUser 
                                                ? Colors.white 
                                                : Colors.black87,
                                            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 4)),
                                        ResponsiveText(
                                          _formatTimestamp(message['timestamp']),
                                          style: TextStyle(
                                            color: isCurrentUser 
                                                ? Colors.white70 
                                                : Colors.grey.shade600,
                                            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (isCurrentUser) ...[
                                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 8)),
                                  CircleAvatar(
                                    radius: ResponsiveUtils.getResponsiveSpacing(context, 16),
                                    backgroundColor: const Color(0xFF6366F1),
                                    child: Icon(
                                      Icons.person,
                                      color: Colors.white,
                                      size: ResponsiveUtils.getResponsiveIconSize(context, 16),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return PlatformCard(
      margin: ResponsiveUtils.getResponsiveMargin(context),
      child: Row(
        children: [
          Expanded(
            child: PlatformTextField(
              controller: _messageController,
              hintText: 'Type a message...',
              maxLines: null,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 12)),
          PlatformButton(
            onPressed: _sendMessage,
            child: Icon(
              Icons.send, 
              color: Colors.white,
              size: ResponsiveUtils.getResponsiveIconSize(context, 20),
            ),
          ),
        ],
      ),
    );
  }
}
