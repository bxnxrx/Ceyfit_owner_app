import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _isLoading = false;
  bool _isVisible = false;
  bool _isHoveringBtn = false;

  late AnimationController _animCtrl;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _opacity = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic);
    _scale = Tween<double>(begin: 0.95, end: 1).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack),
    );

    // mimic your React setTimeout(() => setIsVisible(true), 100)
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() => _isVisible = true);
        _animCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Colors mapped from your React `theme.light`/`theme.dark`
  ({
    Color error,
    Gradient bg,
    Color cardBorder,
    Color textPrimary,
    Color textSecondary,
    Color inputBg,
    Color inputBorder,
    Color inputFocusBorder,
    Gradient buttonGradient,
    List<BoxShadow> shadow
  }) _theme(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isDark) {
      return (
        error: const Color(0xffe53e3e),
        bg: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff667eea), Color(0xff764ba2)],
        ),
        cardBorder: const Color.fromRGBO(0, 0, 0, 0.10),
        textPrimary: const Color(0xff2d3748),
        textSecondary: const Color(0xff4a5568),
        inputBg: const Color.fromRGBO(255, 255, 255, 0.80),
        inputBorder: const Color.fromRGBO(0, 0, 0, 0.10),
        inputFocusBorder: const Color(0xff4facfe),
        buttonGradient: const LinearGradient(
          colors: [Color(0xff4facfe), Color(0xff00f2fe)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shadow: [
          const BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.25),
            blurRadius: 50,
            spreadRadius: -12,
            offset: Offset(0, 25),
          ),
        ]
      );
    }

    return (
      error: const Color(0xffff6b6b),
      bg: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff0c0c0c), Color(0xff1a1a1a), Color(0xff2d2d2d)],
      ),
      cardBorder: const Color.fromRGBO(255, 255, 255, 0.10),
      textPrimary: Colors.white,
      textSecondary: const Color.fromRGBO(255, 255, 255, 0.70),
      inputBg: const Color.fromRGBO(255, 255, 255, 0.05),
      inputBorder: const Color.fromRGBO(255, 255, 255, 0.10),
      inputFocusBorder: const Color(0xff4ecdc4),
      buttonGradient: const LinearGradient(
        colors: [Color(0xffff6b6b), Color(0xfffeca57)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      shadow: [
        const BoxShadow(
          color: Color.fromRGBO(0, 0, 0, 0.50),
          blurRadius: 50,
          spreadRadius: -12,
          offset: Offset(0, 25),
        ),
      ]
    );
  }

  Future<void> _submit() async {
    final theme = _theme(context);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await Future.delayed(
          const Duration(milliseconds: 1000)); // simulated delay
      const testUsername = 'admin';
      const testPassword = '1234';

      if (_usernameCtrl.text.trim() == testUsername &&
          _passwordCtrl.text == testPassword) {
        if (!mounted) return;
        // Navigate to your dashboard route
        Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Invalid username or password'),
            backgroundColor: theme.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Login failed. Please try again.'),
          backgroundColor: theme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputBorder _outline(Color color, {double width = 2, double radius = 12}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = _theme(context);

    // Responsive paddings similar to your media queries
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final isMobile = w <= 768;
    final isSmallMobile = w <= 480;
    final isShortScreen = h <= 600; // Add height check

    final cardMaxWidth = w >= 1400
        ? 450.0
        : (w >= 1025 ? 400.0 : (w >= 769 ? 420.0 : double.infinity));

    // Reduce padding on short screens
    final cardPadding = EdgeInsets.symmetric(
      horizontal: isSmallMobile ? 16 : (isMobile ? 20 : 32),
      vertical:
          isShortScreen ? 16 : (isSmallMobile ? 20 : (isMobile ? 28 : 40)),
    );

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(gradient: t.bg),
          ),

          // Radial "bubbles" overlay similar to your CSS radial-gradients
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(seconds: 2),
                opacity: _isVisible ? 1 : 0,
                child: Stack(
                  children: [
                    // bottom-left-ish
                    Align(
                      alignment: const Alignment(-0.6, 0.8),
                      child: Container(
                        width: w * 0.7,
                        height: w * 0.7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          // Light/dark handled by blend with bg via opacity below
                          gradient: RadialGradient(
                            colors: [
                              Color.fromRGBO(255, 107, 107, 0.10),
                              Colors.transparent
                            ],
                            stops: [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                    // top-right-ish
                    Align(
                      alignment: const Alignment(0.8, -0.6),
                      child: Container(
                        width: w * 0.7,
                        height: w * 0.7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Color.fromRGBO(76, 201, 240, 0.10),
                              Colors.transparent
                            ],
                            stops: [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content - Made scrollable to prevent overflow
          SafeArea(
            child: Center(
              child: AnimatedBuilder(
                animation: _animCtrl,
                builder: (context, _) {
                  return Opacity(
                    opacity: _opacity.value,
                    child: Transform.scale(
                      scale: _scale.value,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallMobile ? 8 : (isMobile ? 12 : 16),
                          vertical: isShortScreen
                              ? 4
                              : (isSmallMobile ? 8 : (isMobile ? 12 : 16)),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: cardMaxWidth,
                            maxHeight:
                                h * 0.95, // Limit height to 95% of screen
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(isMobile ? 20 : 24),
                              border: Border.all(color: t.cardBorder),
                              boxShadow: t.shadow,
                            ),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(isMobile ? 20 : 24),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                child: Container(
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color.fromRGBO(
                                          255, 255, 255, 0.03)
                                      : const Color.fromRGBO(
                                          255, 255, 255, 0.95),
                                  child: SingleChildScrollView(
                                    // Add scrolling capability
                                    padding: cardPadding,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        // Logo circle
                                        Column(
                                          children: [
                                            Container(
                                              width: isShortScreen
                                                  ? 60
                                                  : (isMobile ? 70 : 80),
                                              height: isShortScreen
                                                  ? 60
                                                  : (isMobile ? 70 : 80),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: t.buttonGradient,
                                                border: Border.all(
                                                    color: t.cardBorder,
                                                    width: 2),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? const Color.fromRGBO(
                                                            255, 107, 107, 0.3)
                                                        : const Color.fromRGBO(
                                                            79, 172, 254, 0.3),
                                                    blurRadius: 30,
                                                  ),
                                                ],
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                '🏋️',
                                                style: TextStyle(
                                                  fontSize: isShortScreen
                                                      ? 24
                                                      : (isMobile ? 28 : 32),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                                height: isShortScreen ? 8 : 12),
                                            Text(
                                              'Welcome Back',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: isShortScreen
                                                    ? 20
                                                    : (isMobile ? 24 : 28),
                                                fontWeight: FontWeight.w700,
                                                color: t.textPrimary,
                                              ),
                                            ),
                                            SizedBox(
                                                height: isShortScreen ? 4 : 8),
                                            Text(
                                              'Sign in to your gym management account',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: isShortScreen
                                                    ? 13
                                                    : (isMobile ? 14.5 : 16),
                                                height: 1.5,
                                                color: t.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                            height: isShortScreen
                                                ? 16
                                                : (isMobile ? 20 : 24)),

                                        // Form
                                        Form(
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              // Username
                                              _LabeledField(
                                                label: 'Username',
                                                textColor: t.textSecondary,
                                                isShortScreen: isShortScreen,
                                                child: Focus(
                                                  onFocusChange: (_) =>
                                                      setState(() {}),
                                                  child: TextFormField(
                                                    controller: _usernameCtrl,
                                                    focusNode: _usernameFocus,
                                                    textInputAction:
                                                        TextInputAction.next,
                                                    style: TextStyle(
                                                        color: t.textPrimary,
                                                        fontSize:
                                                            isMobile ? 16 : 16),
                                                    decoration: InputDecoration(
                                                      hintText:
                                                          'Enter your username',
                                                      filled: true,
                                                      fillColor: t.inputBg,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                        vertical: isShortScreen
                                                            ? 12
                                                            : (isMobile
                                                                ? 14
                                                                : 16),
                                                        horizontal:
                                                            isMobile ? 16 : 20,
                                                      ),
                                                      border: _outline(
                                                          t.inputBorder),
                                                      enabledBorder: _outline(
                                                          t.inputBorder),
                                                      focusedBorder: _outline(
                                                          t.inputFocusBorder),
                                                    ),
                                                    validator: (v) {
                                                      final value =
                                                          (v ?? '').trim();
                                                      if (value.isEmpty) {
                                                        return 'Username is required';
                                                      }
                                                      if (value.length < 3) {
                                                        return 'Username must be at least 3 characters';
                                                      }
                                                      return null;
                                                    },
                                                    onFieldSubmitted: (_) =>
                                                        _passwordFocus
                                                            .requestFocus(),
                                                  ),
                                                ),
                                              ),

                                              SizedBox(
                                                  height: isShortScreen
                                                      ? 12
                                                      : (isMobile ? 16 : 18)),

                                              // Password
                                              _LabeledField(
                                                label: 'Password',
                                                textColor: t.textSecondary,
                                                isShortScreen: isShortScreen,
                                                child: Focus(
                                                  onFocusChange: (_) =>
                                                      setState(() {}),
                                                  child: TextFormField(
                                                    controller: _passwordCtrl,
                                                    focusNode: _passwordFocus,
                                                    obscureText: true,
                                                    style: TextStyle(
                                                        color: t.textPrimary,
                                                        fontSize:
                                                            isMobile ? 16 : 16),
                                                    decoration: InputDecoration(
                                                      hintText:
                                                          'Enter your password',
                                                      filled: true,
                                                      fillColor: t.inputBg,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                        vertical: isShortScreen
                                                            ? 12
                                                            : (isMobile
                                                                ? 14
                                                                : 16),
                                                        horizontal:
                                                            isMobile ? 16 : 20,
                                                      ),
                                                      border: _outline(
                                                          t.inputBorder),
                                                      enabledBorder: _outline(
                                                          t.inputBorder),
                                                      focusedBorder: _outline(
                                                          t.inputFocusBorder),
                                                    ),
                                                    validator: (v) {
                                                      final value = (v ?? '');
                                                      if (value
                                                          .trim()
                                                          .isEmpty) {
                                                        return 'Password is required';
                                                      }
                                                      if (value.length < 4) {
                                                        return 'Password must be at least 4 characters';
                                                      }
                                                      return null;
                                                    },
                                                    onFieldSubmitted: (_) =>
                                                        _submit(),
                                                  ),
                                                ),
                                              ),

                                              SizedBox(
                                                  height: isShortScreen
                                                      ? 14
                                                      : (isMobile ? 18 : 20)),

                                              // Submit button
                                              MouseRegion(
                                                onEnter: (_) {
                                                  if (kIsWeb &&
                                                      !_isLoading &&
                                                      !isMobile) {
                                                    setState(() =>
                                                        _isHoveringBtn = true);
                                                  }
                                                },
                                                onExit: (_) {
                                                  if (kIsWeb && !isMobile) {
                                                    setState(() =>
                                                        _isHoveringBtn = false);
                                                  }
                                                },
                                                child: AnimatedScale(
                                                  duration: const Duration(
                                                      milliseconds: 140),
                                                  scale: (_isHoveringBtn &&
                                                          !isMobile &&
                                                          !_isLoading)
                                                      ? 1.02
                                                      : 1.0,
                                                  child: SizedBox(
                                                    height: isShortScreen
                                                        ? 44
                                                        : (isMobile ? 48 : 52),
                                                    child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            t.buttonGradient,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    isMobile
                                                                        ? 10
                                                                        : 12),
                                                      ),
                                                      child: ElevatedButton(
                                                        style: ElevatedButton
                                                            .styleFrom(
                                                          backgroundColor:
                                                              Colors
                                                                  .transparent,
                                                          shadowColor: Colors
                                                              .transparent,
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        isMobile
                                                                            ? 10
                                                                            : 12),
                                                          ),
                                                        ),
                                                        onPressed: _isLoading
                                                            ? null
                                                            : _submit,
                                                        child: _isLoading
                                                            ? Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  SizedBox(
                                                                    width: 20,
                                                                    height: 20,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      strokeWidth:
                                                                          2,
                                                                      valueColor:
                                                                          AlwaysStoppedAnimation<
                                                                              Color>(
                                                                        Theme.of(context)
                                                                            .colorScheme
                                                                            .onPrimary,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 8),
                                                                  const Text(
                                                                      'Signing In...'),
                                                                ],
                                                              )
                                                            : const Text(
                                                                'Sign In',
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        17,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600),
                                                              ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),

                                              SizedBox(
                                                  height: isShortScreen
                                                      ? 12
                                                      : (isMobile ? 16 : 18)),

                                              // Forgot password link
                                              Center(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    // TODO: handle forgot password
                                                  },
                                                  child: Padding(
                                                    padding: EdgeInsets.all(
                                                        isMobile ? 8 : 4),
                                                    child: Text(
                                                      'Forgot your password?',
                                                      style: TextStyle(
                                                        color:
                                                            t.inputFocusBorder,
                                                        fontSize: isShortScreen
                                                            ? 12.5
                                                            : (isMobile
                                                                ? 13.5
                                                                : 14.5),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Color textColor;
  final Widget child;
  final bool isShortScreen;

  const _LabeledField({
    required this.label,
    required this.textColor,
    required this.child,
    this.isShortScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 768;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: isShortScreen ? 4 : 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isShortScreen ? 12.5 : (isMobile ? 13.5 : 14.5),
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
