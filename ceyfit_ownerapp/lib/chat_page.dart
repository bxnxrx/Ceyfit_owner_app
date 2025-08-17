import 'dart:ui';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  ChatContact? selectedContact;
  String searchTerm = '';
  String newMessage = '';
  Map<String, List<ChatMessage>> chatMessages = {};
  bool isVisible = false;
  bool isMobile = false;
  bool isMobileMenuOpen = false;
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _messagesController = ScrollController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Mock Data - Members and Staff
  final List<ChatContact> mockContacts = [
    ChatContact(
      id: 'member-1',
      name: 'Alex Rodriguez',
      type: ContactType.member,
      avatar: '👨‍💼',
      status: ContactStatus.online,
      lastSeen: DateTime.now(),
      membershipType: 'Premium',
    ),
    ChatContact(
      id: 'member-2',
      name: 'Sarah Johnson',
      type: ContactType.member,
      avatar: '👩‍💼',
      status: ContactStatus.offline,
      lastSeen: DateTime.now().subtract(const Duration(hours: 1)),
      membershipType: 'Basic',
    ),
    ChatContact(
      id: 'staff-1',
      name: 'Mike Wilson (Trainer)',
      type: ContactType.staff,
      avatar: '💪',
      status: ContactStatus.online,
      lastSeen: DateTime.now(),
      role: 'Personal Trainer',
    ),
    ChatContact(
      id: 'member-3',
      name: 'Emily Davis',
      type: ContactType.member,
      avatar: '👩‍🦰',
      status: ContactStatus.online,
      lastSeen: DateTime.now(),
      membershipType: 'Elite',
    ),
    ChatContact(
      id: 'staff-2',
      name: 'Jessica Martinez (Nutritionist)',
      type: ContactType.staff,
      avatar: '🥗',
      status: ContactStatus.offline,
      lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
      role: 'Nutritionist',
    ),
    ChatContact(
      id: 'member-4',
      name: 'David Thompson',
      type: ContactType.member,
      avatar: '👨‍🦲',
      status: ContactStatus.away,
      lastSeen: DateTime.now().subtract(const Duration(minutes: 30)),
      membershipType: 'Premium',
    ),
    ChatContact(
      id: 'staff-3',
      name: 'Anna Miller (Reception)',
      type: ContactType.staff,
      avatar: '💁‍♀️',
      status: ContactStatus.online,
      lastSeen: DateTime.now(),
      role: 'Receptionist',
    ),
    ChatContact(
      id: 'member-5',
      name: 'Robert Brown',
      type: ContactType.member,
      avatar: '🧔',
      status: ContactStatus.offline,
      lastSeen: DateTime.now().subtract(const Duration(days: 1)),
      membershipType: 'Basic',
    ),
  ];

  // Mock Chat Messages
  final Map<String, List<ChatMessage>> mockMessages = {
    'member-1': [
      ChatMessage(
        id: '1',
        text: "Hi! I wanted to ask about upgrading my membership plan",
        sender: MessageSender.contact,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        status: MessageStatus.delivered,
      ),
      ChatMessage(
        id: '2',
        text:
            "Hello Alex! I'd be happy to help you with that. What specific features are you interested in?",
        sender: MessageSender.admin,
        timestamp: DateTime.now().subtract(const Duration(minutes: 58)),
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: '3',
        text:
            "I'm interested in the personal training sessions and nutrition consultation",
        sender: MessageSender.contact,
        timestamp: DateTime.now().subtract(const Duration(minutes: 57)),
        status: MessageStatus.delivered,
      ),
    ],
    'staff-2': [
      ChatMessage(
        id: '1',
        text: "Hey, I have a question about the new member Alex Rodriguez",
        sender: MessageSender.contact,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: '2',
        text: "Sure! What would you like to know about Alex?",
        sender: MessageSender.admin,
        timestamp:
            DateTime.now().subtract(const Duration(hours: 1, minutes: 58)),
        status: MessageStatus.read,
      ),
    ],
  };

  @override
  void initState() {
    super.initState();
    chatMessages = mockMessages;

    // Show sidebar by default on mobile
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final width = MediaQuery.of(context).size.width;
        if (width <= 768) {
          setState(() {
            isMobile = true;
            isMobileMenuOpen = true; // Show sidebar by default on mobile
          });
        }
      });
    }

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() => isVisible = true);
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _messageController.dispose();
    _searchController.dispose();
    _messagesController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.of(context).size.width;
    final newIsMobile = width <= 768;
    if (newIsMobile != isMobile) {
      setState(() {
        isMobile = newIsMobile;
        // Show sidebar by default on mobile when opening chat
        if (newIsMobile && selectedContact == null) {
          isMobileMenuOpen = true;
        }
      });
    }
  }

  List<ChatContact> get filteredContacts {
    return mockContacts.where((contact) {
      return contact.name.toLowerCase().contains(searchTerm.toLowerCase());
    }).toList();
  }

  Color _getStatusColor(ContactStatus status) {
    switch (status) {
      case ContactStatus.online:
        return const Color(0xFF4ecdc4);
      case ContactStatus.away:
        return const Color(0xFFfeca57);
      case ContactStatus.offline:
        return Colors.white54;
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  String _formatLastSeen(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  void _scrollToBottom() {
    if (_messagesController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_messagesController.hasClients) {
          _messagesController.animateTo(
            _messagesController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _handleContactSelect(ChatContact contact) {
    setState(() {
      selectedContact = contact;
      isMobileMenuOpen = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _handleSendMessage() {
    if (newMessage.trim().isEmpty || selectedContact == null) return;

    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: newMessage.trim(),
      sender: MessageSender.admin,
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
    );

    setState(() {
      chatMessages[selectedContact!.id] = [
        ...(chatMessages[selectedContact!.id] ?? []),
        message,
      ];
      newMessage = '';
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate auto-reply
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && selectedContact != null) {
        final responses = [
          "Thanks for the quick response!",
          "That sounds great, I'll be there.",
          "Perfect, looking forward to it!",
          "Got it, thanks for the information.",
          "Awesome, see you soon!"
        ];

        final randomResponse =
            responses[DateTime.now().millisecond % responses.length];

        final autoReply = ChatMessage(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          text: randomResponse,
          sender: MessageSender.contact,
          timestamp: DateTime.now(),
          status: MessageStatus.delivered,
        );

        setState(() {
          chatMessages[selectedContact!.id] = [
            ...(chatMessages[selectedContact!.id] ?? []),
            autoReply,
          ];
        });

        _scrollToBottom();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0c0c0c), Color(0xFF1a1a1a), Color(0xFF2d2d2d)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Stack(
              children: [
                // Main content
                Row(
                  children: [
                    // Sidebar for desktop
                    if (!isMobile)
                      SizedBox(
                        width: 350,
                        child: _buildSidebar(),
                      ),

                    // Chat container
                    Expanded(
                      child: SizedBox(
                        height: double.infinity,
                        child: _buildChatContainer(),
                      ),
                    ),
                  ],
                ),

                // Mobile overlay
                if (isMobile && isMobileMenuOpen)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => setState(() => isMobileMenuOpen = false),
                      child: Container(
                        color: Colors.black.withOpacity(0.7),
                      ),
                    ),
                  ),

                // Mobile sidebar
                if (isMobile)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    left: isMobileMenuOpen
                        ? 0
                        : -MediaQuery.of(context).size.width,
                    top: 0,
                    bottom: 0,
                    width: MediaQuery.of(context).size.width * 0.85,
                    child: _buildSidebar(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        border: const Border(
          right: BorderSide(
            color: Color.fromRGBO(255, 255, 255, 0.1),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Column(
            children: [
              // Sidebar Header
              Container(
                padding: EdgeInsets.only(
                  left: isMobile ? 16 : 24,
                  right: isMobile ? 16 : 24,
                  top: isMobile ? 16 : 24, // Reduced top padding for mobile
                  bottom: 24,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Color.fromRGBO(255, 255, 255, 0.1),
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    // Header with close button for mobile - remove "Gym Chat" title
                    if (isMobile)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () =>
                                setState(() => isMobileMenuOpen = false),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      )
                    else
                      const SizedBox(height: 0), // No header for desktop

                    // All Conversations Button
                    GestureDetector(
                      onTap: () {
                        print('Navigate to all conversations');
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4facfe).withOpacity(0.2),
                          border: Border.all(
                            color: const Color(0xFF4facfe).withOpacity(0.3),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Text('📥', style: TextStyle(fontSize: 16)),
                            SizedBox(width: 8),
                            Text(
                              'All Conversations',
                              style: TextStyle(
                                color: Color(0xFF4facfe),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Search Input
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => searchTerm = value),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search members and staff...',
                        hintStyle:
                            TextStyle(color: Colors.white.withOpacity(0.5)),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.white.withOpacity(0.7),
                        ),
                        filled: true,
                        fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color.fromRGBO(255, 255, 255, 0.1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color.fromRGBO(255, 255, 255, 0.1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF4facfe),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Contacts List
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(isMobile ? 12 : 16),
                  itemCount: filteredContacts.length,
                  itemBuilder: (context, index) {
                    final contact = filteredContacts[index];
                    final isSelected = selectedContact?.id == contact.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF4facfe).withOpacity(0.2)
                            : Colors.transparent,
                        border: isSelected
                            ? Border.all(
                                color: const Color(0xFF4facfe).withOpacity(0.3),
                              )
                            : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () => _handleContactSelect(contact),
                        leading: Stack(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: const Color(0xFF4facfe),
                              child: Text(
                                contact.avatar,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(contact.status),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        title: Text(
                          contact.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${contact.type.name.capitalize()} • ${contact.status == ContactStatus.online ? 'Online' : _formatLastSeen(contact.lastSeen)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatContainer() {
    return Container(
      height: double.infinity,
      child: Column(
        children: [
          // Only show chat header when a contact is selected
          if (selectedContact != null)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 24,
                vertical: isMobile ? 12 : 16,
              ),
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.05),
                border: Border(
                  bottom: BorderSide(
                    color: Color.fromRGBO(255, 255, 255, 0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Mobile menu button - only show if mobile and no standard header
                  if (isMobile)
                    Container(
                      margin: const EdgeInsets.only(right: 12),
                      child: IconButton(
                        onPressed: () =>
                            setState(() => isMobileMenuOpen = true),
                        icon: const Icon(Icons.menu,
                            color: Colors.white, size: 24),
                        padding: const EdgeInsets.all(8),
                        constraints:
                            const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                    ),

                  // Chat title with selected contact
                  Expanded(
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: isMobile ? 18 : 20,
                              backgroundColor: const Color(0xFF4facfe),
                              child: Text(
                                selectedContact!.avatar,
                                style: TextStyle(fontSize: isMobile ? 14 : 16),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: isMobile ? 8 : 10,
                                height: isMobile ? 8 : 10,
                                decoration: BoxDecoration(
                                  color:
                                      _getStatusColor(selectedContact!.status),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                selectedContact!.name,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: isMobile ? 16 : 18,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                selectedContact!.status == ContactStatus.online
                                    ? 'Online now'
                                    : 'Last seen ${_formatLastSeen(selectedContact!.lastSeen)}',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: isMobile ? 12 : 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Messages or Empty State
          Expanded(
            child: Container(
              width: double.infinity,
              child: selectedContact != null
                  ? _buildMessagesView()
                  : _buildConversationsView(), // Show conversations instead of empty state
            ),
          ),

          // Input Container
          if (selectedContact != null) _buildInputContainer(),
        ],
      ),
    );
  }

  Widget _buildMessagesView() {
    final messages = chatMessages[selectedContact!.id] ?? [];

    return Container(
      width: double.infinity,
      child: ListView.builder(
        controller: _messagesController,
        padding: EdgeInsets.only(
          left: isMobile ? 16 : 24,
          right: isMobile ? 16 : 24,
          top: isMobile ? 16 : 24,
          bottom: isMobile ? 8 : 16,
        ),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          final isAdmin = message.sender == MessageSender.admin;

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment:
                  isAdmin ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width *
                        (isMobile ? 0.8 : 0.7),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 20,
                    vertical: isMobile ? 12 : 14,
                  ),
                  decoration: BoxDecoration(
                    color: isAdmin
                        ? const Color(0xFF4facfe)
                        : const Color.fromRGBO(255, 255, 255, 0.1),
                    borderRadius: BorderRadius.circular(18).copyWith(
                      bottomRight: isAdmin ? const Radius.circular(6) : null,
                      bottomLeft: !isAdmin ? const Radius.circular(6) : null,
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 14 : 15,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: isMobile ? 11 : 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildConversationsView() {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // No custom header for mobile - let MobileHeader handle it
          if (!isMobile)
            const Text(
              'All Conversations',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),

          SizedBox(height: isMobile ? 0 : 24), // No extra spacing for mobile

          // Recent conversations list
          Expanded(
            child: ListView.builder(
              itemCount: filteredContacts.length,
              itemBuilder: (context, index) {
                final contact = filteredContacts[index];
                final hasMessages = chatMessages.containsKey(contact.id) &&
                    chatMessages[contact.id]!.isNotEmpty;
                final lastMessage =
                    hasMessages ? chatMessages[contact.id]!.last : null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(255, 255, 255, 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 0.1),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    onTap: () => _handleContactSelect(contact),
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFF4facfe),
                          child: Text(
                            contact.avatar,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: _getStatusColor(contact.status),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    title: Text(
                      contact.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${contact.type.name.capitalize()} • ${contact.status == ContactStatus.online ? 'Online' : _formatLastSeen(contact.lastSeen)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        if (hasMessages) ...[
                          const SizedBox(height: 4),
                          Text(
                            lastMessage!.text,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                    trailing: hasMessages
                        ? Text(
                            _formatTime(lastMessage!.timestamp),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          )
                        : const Icon(
                            Icons.chat_bubble_outline,
                            color: Colors.white54,
                            size: 20,
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputContainer() {
    return Container(
      padding: EdgeInsets.only(
        left: isMobile ? 16 : 24,
        right: isMobile ? 16 : 24,
        top: isMobile ? 16 : 24,
        bottom: isMobile ? 32 : 24, // Extra bottom padding for mobile safe area
      ),
      decoration: const BoxDecoration(
        color: Color.fromRGBO(255, 255, 255, 0.05),
        border: Border(
          top: BorderSide(
            color: Color.fromRGBO(255, 255, 255, 0.1),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: isMobile ? 120 : 150,
                ),
                child: TextField(
                  controller: _messageController,
                  onChanged: (value) => setState(() => newMessage = value),
                  onSubmitted: (_) => _handleSendMessage(),
                  maxLines: null,
                  minLines: 1,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Type your message...',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 16,
                    ),
                    filled: true,
                    fillColor: const Color.fromRGBO(255, 255, 255, 0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(
                        color: Color.fromRGBO(255, 255, 255, 0.1),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(
                        color: Color.fromRGBO(255, 255, 255, 0.1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(
                        color: Color(0xFF4facfe),
                        width: 2,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 20,
                      vertical: isMobile ? 14 : 16,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: isMobile ? 48 : 56,
              height: isMobile ? 48 : 56,
              decoration: BoxDecoration(
                color: newMessage.trim().isNotEmpty
                    ? const Color(0xFF4facfe)
                    : Colors.white24,
                borderRadius: BorderRadius.circular(25),
              ),
              child: IconButton(
                onPressed:
                    newMessage.trim().isNotEmpty ? _handleSendMessage : null,
                icon: Icon(
                  Icons.send,
                  color: Colors.white,
                  size: isMobile ? 20 : 24,
                ),
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data Models
enum ContactType { member, staff }

enum ContactStatus { online, away, offline }

enum MessageSender { contact, admin }

enum MessageStatus { sent, delivered, read }

class ChatContact {
  final String id;
  final String name;
  final ContactType type;
  final String avatar;
  final ContactStatus status;
  final DateTime lastSeen;
  final String? membershipType;
  final String? role;

  ChatContact({
    required this.id,
    required this.name,
    required this.type,
    required this.avatar,
    required this.status,
    required this.lastSeen,
    this.membershipType,
    this.role,
  });
}

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final MessageStatus status;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    required this.status,
  });
}

// Extension for string capitalization
extension StringExtension on String {
  String capitalize() {
    return this[0].toUpperCase() + substring(1);
  }
}
