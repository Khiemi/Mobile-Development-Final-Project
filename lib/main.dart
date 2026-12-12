import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_dashboard/storage/budget_database.dart';

const _navy = Color(0xFF0D223D);
const _green = Color(0xFF159889);
const _mint = Color(0xFF70DCC0);
const _page = Color(0xFFF7FCFB);
const _muted = Color(0xFF7C8794);
const _line = Color(0xFFE7EEEC);
const _logoAsset = 'assets/images/gobudget_logo_transparent.png';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  BudgetDatabase.configureForPlatform();
  runApp(const GoBudgetApp());
}

class GoBudgetApp extends StatelessWidget {
  const GoBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoBudget',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _page,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          primary: _navy,
          secondary: _green,
          surface: Colors.white,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: _navy,
          displayColor: _navy,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _green, width: 1.5),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const GetStartedScreen()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: _AuthFrame(
          child: Container(
            color: _navy,
            child: const Center(child: _BrandLockup()),
          ),
        ),
      ),
    );
  }
}

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: _AuthFrame(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  color: _navy,
                  child: Stack(
                    children: [
                      const Positioned.fill(child: _BrandWatermarkPattern()),
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 42),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _BrandLockup(),
                              SizedBox(height: 32),
                              Text(
                                'Keep your budget on\ntrack, wherever you go',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(28, 17, 28, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Hello!',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        style: _authButtonStyle,
                        child: const Text('Get Started'),
                      ),
                    ),
                    const SizedBox(height: 11),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text(
                          'By logging in you are agreeing to our ',
                          style: TextStyle(color: _muted, fontSize: 10),
                        ),
                        _PolicyLink(
                          label: 'Terms & Conditions',
                          onTap: () =>
                              _showPolicy(context, 'Terms & Conditions'),
                        ),
                        const Text(
                          ' and ',
                          style: TextStyle(color: _muted, fontSize: 10),
                        ),
                        _PolicyLink(
                          label: 'Privacy Policy',
                          onTap: () => _showPolicy(context, 'Privacy Policy'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFormFrame(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LabeledAuthField(
              label: 'Email Address',
              hint: 'Enter your email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Enter your email';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            _LabeledAuthField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passwordController,
              obscureText: true,
              validator: (value) =>
                  (value?.isEmpty ?? true) ? 'Enter your password' : null,
            ),
            const SizedBox(height: 16),
            const _SocialDivider(label: 'Log In with'),
            const SizedBox(height: 8),
            _SocialButtons(onPressed: () => _showSocialSignInMessage(context)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              style: _authButtonStyle,
              child: const Text('Log In'),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                const Text(
                  'Don’t have an account? ',
                  style: TextStyle(color: Colors.black, fontSize: 11),
                ),
                _PolicyLink(
                  label: 'Sign Up',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignupScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _continueToDashboard(context);
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFormFrame(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LabeledAuthField(
              label: 'Email or Phone',
              hint: 'Enter your Email/Phone',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Enter your email or phone'
                  : null,
            ),
            const SizedBox(height: 12),
            _LabeledAuthField(
              label: 'Full name',
              hint: 'Enter your full name',
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Enter your full name'
                  : null,
            ),
            const SizedBox(height: 12),
            _LabeledAuthField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passwordController,
              obscureText: true,
              validator: (value) =>
                  (value?.isEmpty ?? true) ? 'Enter your password' : null,
            ),
            const SizedBox(height: 12),
            _LabeledAuthField(
              label: 'Confirm password',
              hint: 'Re-enter your password',
              controller: _confirmPasswordController,
              obscureText: true,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Confirm your password';
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              style: _authButtonStyle,
              child: const Text('Sign Up'),
            ),
            const SizedBox(height: 16),
            const _SocialDivider(label: 'Sign up with'),
            const SizedBox(height: 8),
            _SocialButtons(onPressed: () => _showSocialSignInMessage(context)),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(color: Colors.black, fontSize: 11),
                ),
                _PolicyLink(
                  label: 'Log In',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _continueToDashboard(context, initialName: _nameController.text.trim());
  }
}

class _AuthFrame extends StatelessWidget {
  const _AuthFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: SizedBox(
            width: constraints.maxWidth < 460 ? constraints.maxWidth : 460,
            height: constraints.maxHeight,
            child: child,
          ),
        );
      },
    );
  }
}

class _AuthFormFrame extends StatelessWidget {
  const _AuthFormFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: _AuthFrame(
          child: Column(
            children: [
              Container(
                height: 150,
                width: double.infinity,
                color: _navy,
                child: const Center(child: _BrandLockup(compact: true)),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 5,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          _logoAsset,
          width: compact ? 86 : 116,
          height: compact ? 62 : 82,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 1),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: compact ? 18 : 23,
              fontWeight: FontWeight.w900,
              letterSpacing: -.5,
            ),
            children: const [
              TextSpan(
                text: 'Go',
                style: TextStyle(color: _green),
              ),
              TextSpan(
                text: 'Budget',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        Text(
          'S I N C E  2 0 2 6',
          style: TextStyle(
            color: _mint,
            fontSize: compact ? 7 : 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _BrandWatermarkPattern extends StatelessWidget {
  const _BrandWatermarkPattern();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: .07,
        child: GridView.count(
          crossAxisCount: 3,
          childAspectRatio: 1.1,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(
            12,
            (_) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(_logoAsset, width: 52, height: 40),
                const Text(
                  'GOBUDGET',
                  style: TextStyle(
                    color: _mint,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledAuthField extends StatefulWidget {
  const _LabeledAuthField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.validator,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final String? Function(String?)? validator;

  @override
  State<_LabeledAuthField> createState() => _LabeledAuthFieldState();
}

class _LabeledAuthFieldState extends State<_LabeledAuthField> {
  late bool _isObscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 4),
          child: Text(
            widget.label,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          obscureText: _isObscured,
          enableSuggestions: !_isObscured,
          autocorrect: false,
          validator: widget.validator,
          style: const TextStyle(fontSize: 12),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(fontSize: 11),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () => setState(() {
                      _isObscured = !_isObscured;
                    }),
                    icon: Icon(
                      _isObscured
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class _SocialDivider extends StatelessWidget {
  const _SocialDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: _muted, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            style: const TextStyle(color: _muted, fontSize: 10),
          ),
        ),
        const Expanded(child: Divider(color: _muted, height: 1)),
      ],
    );
  }
}

class _SocialButtons extends StatelessWidget {
  const _SocialButtons({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialButton(
          label: 'Facebook',
          icon: Icons.facebook_rounded,
          color: const Color(0xFF1877F2),
          onPressed: onPressed,
        ),
        _SocialButton(
          label: 'Google',
          icon: Icons.email_rounded,
          color: const Color(0xFFEA4335),
          onPressed: onPressed,
        ),
        _SocialButton(
          label: 'Instagram',
          icon: Icons.camera_alt_outlined,
          color: const Color(0xFFE1306C),
          onPressed: onPressed,
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, color: color, size: 22),
    );
  }
}

class _PolicyLink extends StatelessWidget {
  const _PolicyLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: _green,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

final _authButtonStyle = FilledButton.styleFrom(
  backgroundColor: _navy,
  foregroundColor: Colors.white,
  padding: const EdgeInsets.symmetric(vertical: 12),
  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  elevation: 3,
);

void _continueToDashboard(
  BuildContext context, {
  String initialName = 'Khiemi',
}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (_) => GoBudgetShell(initialName: initialName),
    ),
    (_) => false,
  );
}

class GoBudgetShell extends StatefulWidget {
  const GoBudgetShell({this.initialName = 'Khiemi', super.key});

  final String initialName;

  @override
  State<GoBudgetShell> createState() => _GoBudgetShellState();
}

class _GoBudgetShellState extends State<GoBudgetShell> {
  int _selectedIndex = 0;
  bool _showProfile = false;
  bool _showTransfer = false;
  late String _displayName;
  late String _username;
  final String _currency = 'PHP (₱)';
  double _monthlyBudget = 10000;
  bool _pinEnabled = false;
  bool _storageReady = false;
  String? _storageError;
  double _incomeTotal = 6200;
  double _expenseTotal = 1200;
  String _initialExpenseCategory = 'Food';
  final List<_Transaction> _transactions = List<_Transaction>.of(
    _TransactionList.sampleItems,
  );
  final Map<String, double> _walletBalances = {
    'Cash Wallet': 3800,
    'E-wallet': 1200,
    'Savings': 5200,
  };

  static const _destinations = [
    _NavDestination('Home', Icons.home_rounded),
    _NavDestination('Wallet', Icons.account_balance_wallet_rounded),
    _NavDestination('Add', Icons.add_rounded),
    _NavDestination('Notif.', Icons.notifications_rounded),
    _NavDestination('History', Icons.history_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _displayName = widget.initialName;
    _username = widget.initialName.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9_]'),
      '',
    );
    unawaited(_loadSavedState());
  }

  @override
  Widget build(BuildContext context) {
    if (!_storageReady) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: _storageError == null
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading your saved budget…'),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Could not load your saved budget.'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          setState(() => _storageError = null);
                          unawaited(_loadSavedState());
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    final Widget page;
    if (_showTransfer) {
      page = WalletTransferScreen(
        balances: Map.unmodifiable(_walletBalances),
        onCancel: () => setState(() => _showTransfer = false),
        onTransfer: _completeTransfer,
      );
    } else if (_showProfile) {
      page = ProfileScreen(
        onBack: () => setState(() => _showProfile = false),
        onLogout: _logout,
        name: _displayName,
        username: _username,
        currency: _currency,
        monthlyBudget: _monthlyBudget,
        pinEnabled: _pinEnabled,
        totalBalance: _walletBalances.values.fold<double>(
          0,
          (sum, amount) => sum + amount,
        ),
        entryCount: _transactions.length,
        onProfileChanged: (profile) async {
          setState(() {
            _displayName = profile.$1;
            _username = profile.$2;
          });
          await _persistCurrentState();
        },
        onBudgetChanged: (budget) async {
          setState(() => _monthlyBudget = budget);
          await _persistCurrentState();
        },
        onPinChanged: (enabled) async {
          setState(() => _pinEnabled = enabled);
          await _persistCurrentState();
        },
        onReset: _resetData,
      );
    } else {
      page = switch (_selectedIndex) {
        0 => _HomeScreen(
          onProfile: () => setState(() => _showProfile = true),
          displayName: _displayName,
          incomeTotal: _incomeTotal,
          expenseTotal: _expenseTotal,
          onQuickAdd: _openQuickAdd,
          onHistory: () => _selectTab(4),
          transactions: _transactions,
          onTransactionTap: _showTransactionActions,
          balances: _walletBalances,
        ),
        1 => WalletScreen(
          balances: Map.unmodifiable(_walletBalances),
          onTransfer: () => setState(() => _showTransfer = true),
        ),
        2 => AddTransactionScreen(
          onExit: () => _selectTab(0),
          balances: Map.unmodifiable(_walletBalances),
          initialExpenseCategory: _initialExpenseCategory,
          onSave: _saveTransaction,
        ),
        3 => const NotificationsScreen(),
        _ => _HistoryScreen(
          transactions: _transactions,
          onProfile: () => setState(() => _showProfile = true),
          onTransactionTap: _showTransactionActions,
        ),
      };
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Center(
                    child: SizedBox(
                      width: constraints.maxWidth < 460
                          ? constraints.maxWidth
                          : 460,
                      height: constraints.maxHeight,
                      child: page,
                    ),
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: _line.withValues(alpha: .8)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: .05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: NavigationBar(
                    height: 66,
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) {
                      setState(() {
                        _showProfile = false;
                        _showTransfer = false;
                        _selectedIndex = index;
                        if (index == 2) _initialExpenseCategory = 'Food';
                      });
                    },
                    indicatorColor: const Color(0xFFE6F5F1),
                    labelBehavior:
                        NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: [
                      for (var index = 0; index < _destinations.length; index++)
                        NavigationDestination(
                          icon: index == 2
                              ? _AddNavigationIcon()
                              : Icon(_destinations[index].icon, color: _muted),
                          selectedIcon: index == 2
                              ? _AddNavigationIcon()
                              : Icon(_destinations[index].icon, color: _green),
                          label: _destinations[index].label,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() {
      _showProfile = false;
      _showTransfer = false;
      _selectedIndex = index;
    });
  }

  void _openQuickAdd(String category) {
    setState(() {
      _showProfile = false;
      _showTransfer = false;
      _initialExpenseCategory = category;
      _selectedIndex = 2;
    });
  }

  Future<void> _loadSavedState() async {
    try {
      final saved = await BudgetDatabase.instance.loadSnapshot();
      if (!mounted) return;
      if (saved != null) {
        setState(() {
          _displayName = saved.displayName;
          _username = saved.username;
          _monthlyBudget = saved.monthlyBudget;
          _pinEnabled = saved.pinEnabled;
          _incomeTotal = saved.incomeTotal;
          _expenseTotal = saved.expenseTotal;
          _transactions
            ..clear()
            ..addAll(saved.transactions.map(_fromStoredTransaction));
          _walletBalances
            ..clear()
            ..addAll(saved.walletBalances);
        });
      } else {
        await BudgetDatabase.instance.saveSnapshot(_createSnapshot());
        if (!mounted) return;
      }
      setState(() {
        _storageReady = true;
        _storageError = null;
      });
    } catch (error, stackTrace) {
      debugPrint('Failed to load local budget data: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _storageError = 'Could not load your saved budget.');
    }
  }

  BudgetSnapshot _createSnapshot() {
    return BudgetSnapshot(
      transactions: _transactions.map(_toStoredTransaction).toList(),
      walletBalances: Map.of(_walletBalances),
      displayName: _displayName,
      username: _username,
      monthlyBudget: _monthlyBudget,
      pinEnabled: _pinEnabled,
      incomeTotal: _incomeTotal,
      expenseTotal: _expenseTotal,
    );
  }

  StoredTransaction _toStoredTransaction(_Transaction transaction) {
    return StoredTransaction(
      title: transaction.title,
      wallet: transaction.wallet,
      amount: transaction.amount,
      colorValue: transaction.color.toARGB32(),
      group: transaction.group,
      isIncome: transaction.isIncome,
      isManaged: transaction.managed,
      isTransfer: transaction.isTransfer,
      transferTo: transaction.transferTo,
      category: transaction.category,
    );
  }

  _Transaction _fromStoredTransaction(StoredTransaction transaction) {
    return _Transaction(
      transaction.title,
      transaction.wallet,
      transaction.amount,
      transaction.isTransfer
          ? Icons.swap_horiz_rounded
          : _transactionIcon(transaction.category ?? transaction.title),
      Color(transaction.colorValue),
      transaction.group,
      isIncome: transaction.isIncome,
      managed: transaction.isManaged,
      isTransfer: transaction.isTransfer,
      transferTo: transaction.transferTo,
      category: transaction.category,
    );
  }

  Future<bool> _persistCurrentState() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await BudgetDatabase.instance.saveSnapshot(_createSnapshot());
      return true;
    } catch (error, stackTrace) {
      debugPrint('Failed to save local budget data: $error\n$stackTrace');
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Your changes could not be saved.')),
        );
      }
      return false;
    }
  }

  Future<void> _completeTransfer(String from, String to, double amount) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _walletBalances[from] = _walletBalances[from]! - amount;
      _walletBalances[to] = _walletBalances[to]! + amount;
      _transactions.insert(
        0,
        _Transaction(
          'Transfer to $to',
          from,
          '-${_formatPeso(amount)}',
          Icons.swap_horiz_rounded,
          _green,
          'Today',
          managed: true,
          isTransfer: true,
          transferTo: to,
        ),
      );
      _showTransfer = false;
      _selectedIndex = 1;
    });
    if (!await _persistCurrentState()) return;
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('${_formatPeso(amount)} transferred from $from to $to.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveTransaction({
    required String title,
    required String category,
    required String wallet,
    required double amount,
    required bool isIncome,
    required DateTime date,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final actualAmount = amount.abs();
    if (!isIncome && actualAmount > _walletBalances[wallet]!) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Not enough funds in $wallet for this expense.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final signedAmount = isIncome
        ? '+${_formatPeso(actualAmount)}'
        : '-${_formatPeso(actualAmount)}';
    setState(() {
      _walletBalances[wallet] = isIncome
          ? _walletBalances[wallet]! + actualAmount
          : _walletBalances[wallet]! - actualAmount;
      _transactions.insert(
        0,
        _Transaction(
          title,
          wallet,
          signedAmount,
          _transactionIcon(category),
          isIncome ? _green : const Color(0xFF56A6B0),
          _dateGroup(date),
          isIncome: isIncome,
          managed: true,
          category: category,
        ),
      );
      if (isIncome) {
        _incomeTotal += actualAmount;
      } else {
        _expenseTotal += actualAmount;
      }
      _selectedIndex = 0;
    });
    if (!await _persistCurrentState()) return;
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('${isIncome ? 'Income' : 'Expense'} saved.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showTransactionActions(_Transaction transaction) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                transaction.title,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text('${transaction.amount} · ${transaction.wallet}'),
              Text(transaction.group, style: const TextStyle(color: _muted)),
              const SizedBox(height: 16),
              if (!transaction.isTransfer)
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _editTransaction(transaction);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit transaction'),
                ),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  _deleteTransaction(transaction);
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editTransaction(_Transaction transaction) async {
    final updated = await showDialog<_Transaction>(
      context: context,
      builder: (context) => _TransactionEditDialog(transaction: transaction),
    );
    if (updated == null || !mounted) return;

    final oldAmount = _transactionAmount(transaction);
    final newAmount = _transactionAmount(updated);
    final adjustment = transaction.managed
        ? (updated.isIncome ? newAmount : -newAmount) -
              (transaction.isIncome ? oldAmount : -oldAmount)
        : 0.0;
    final available = _walletBalances[transaction.wallet]! + adjustment;
    if (available < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This edit would overdraw the wallet.')),
      );
      return;
    }
    setState(() {
      _walletBalances[transaction.wallet] = available;
      if (transaction.managed && !transaction.isTransfer) {
        if (transaction.isIncome) _incomeTotal -= oldAmount;
        if (!transaction.isIncome) _expenseTotal -= oldAmount;
        if (updated.isIncome) _incomeTotal += newAmount;
        if (!updated.isIncome) _expenseTotal += newAmount;
      }
      final index = _transactions.indexOf(transaction);
      if (index >= 0) _transactions[index] = updated;
    });
    await _persistCurrentState();
  }

  Future<void> _deleteTransaction(_Transaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text('Delete "${transaction.title}" from your history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final amount = _transactionAmount(transaction);
    if (transaction.isTransfer &&
        transaction.transferTo != null &&
        _walletBalances[transaction.transferTo]! < amount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This transfer cannot be undone because the destination wallet no longer has enough funds.',
          ),
        ),
      );
      return;
    }
    setState(() {
      if (transaction.isTransfer && transaction.transferTo != null) {
        _walletBalances[transaction.wallet] =
            _walletBalances[transaction.wallet]! + amount;
        _walletBalances[transaction.transferTo!] =
            _walletBalances[transaction.transferTo!]! - amount;
      } else if (transaction.managed) {
        _walletBalances[transaction.wallet] = transaction.isIncome
            ? _walletBalances[transaction.wallet]! - amount
            : _walletBalances[transaction.wallet]! + amount;
        if (transaction.isIncome) _incomeTotal -= amount;
        if (!transaction.isIncome) _expenseTotal -= amount;
      }
      _transactions.remove(transaction);
    });
    await _persistCurrentState();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Return to the welcome screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const GetStartedScreen()),
      (_) => false,
    );
  }

  Future<void> _resetData() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _displayName = 'Khiemi';
      _username = 'khiemi';
      _walletBalances
        ..['Cash Wallet'] = 3800
        ..['E-wallet'] = 1200
        ..['Savings'] = 5200;
      _transactions
        ..clear()
        ..addAll(_TransactionList.sampleItems);
      _monthlyBudget = 10000;
      _pinEnabled = false;
      _incomeTotal = 6200;
      _expenseTotal = 1200;
    });
    if (!await _persistCurrentState() || !mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Sample data has been restored.')),
    );
  }
}

class _NavDestination {
  const _NavDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _HomeScreen extends StatefulWidget {
  const _HomeScreen({
    required this.onProfile,
    required this.onQuickAdd,
    required this.onHistory,
    required this.transactions,
    required this.onTransactionTap,
    required this.balances,
    required this.displayName,
    required this.incomeTotal,
    required this.expenseTotal,
  });

  final VoidCallback onProfile;
  final ValueChanged<String> onQuickAdd;
  final VoidCallback onHistory;
  final List<_Transaction> transactions;
  final ValueChanged<_Transaction> onTransactionTap;
  final Map<String, double> balances;
  final String displayName;
  final double incomeTotal;
  final double expenseTotal;

  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  final _carouselController = PageController(viewportFraction: .93);
  int _carouselIndex = 0;

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        _HomeHeader(
          onProfile: widget.onProfile,
          displayName: widget.displayName,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 126,
          child: ScrollConfiguration(
            behavior: const MaterialScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
            ),
            child: PageView(
              controller: _carouselController,
              onPageChanged: (index) => setState(() => _carouselIndex = index),
              children: [
                _DashboardMetricCard(
                  label: 'My budget',
                  amount: _formatPeso(
                    widget.balances.values.fold<double>(
                      0,
                      (sum, amount) => sum + amount,
                    ),
                  ),
                  caption: 'Total Balance',
                  color: _navy,
                ),
                _DashboardMetricCard(
                  label: 'My income',
                  amount: _formatPeso(widget.incomeTotal),
                  caption: 'Total Income',
                  color: _navy,
                ),
                _DashboardMetricCard(
                  label: 'My expenses',
                  amount: '-${_formatPeso(widget.expenseTotal)}',
                  caption: 'Total Expenses',
                  color: _navy,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final active = _carouselIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: active ? 17 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: active ? _green : const Color(0xFFC9D8D4),
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'Quick Add'),
        const SizedBox(height: 10),
        _QuickAddRow(onTap: widget.onQuickAdd),
        const SizedBox(height: 18),
        _SectionTitle(
          title: 'Recent Expenses',
          trailing: 'View history',
          onTrailingTap: widget.onHistory,
        ),
        const SizedBox(height: 9),
        _TransactionList(
          compact: true,
          items: widget.transactions.take(2).toList(),
          onTap: widget.onTransactionTap,
        ),
        const SizedBox(height: 18),
        const _SectionTitle(title: 'Analysis'),
        const SizedBox(height: 10),
        _AnalysisCard(
          title: 'Weekly',
          subtitle: 'Your spending at a glance',
          values: [0.42, 0.72, 0.53, 0.9, 0.62, 0.78, 0.48],
          labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          amount: '₱2,450',
          onTap: () => _showAnalysisDetails(
            context,
            'Weekly spending',
            '₱2,450',
            'Spending by day for the current week.',
          ),
        ),
        const SizedBox(height: 12),
        _AnalysisCard(
          title: 'Monthly',
          subtitle: 'December spending overview',
          values: [0.5, 0.36, 0.68, 0.48],
          labels: ['W1', 'W2', 'W3', 'W4'],
          amount: '₱8,320',
          onTap: () => _showAnalysisDetails(
            context,
            'Monthly spending',
            '₱8,320',
            'Spending by week for October.',
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _AddNavigationIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 25),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onProfile, required this.displayName});

  final VoidCallback onProfile;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hello,',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                '$displayName!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: _navy,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: onProfile,
          borderRadius: BorderRadius.circular(24),
          child: const CircleAvatar(
            radius: 19,
            backgroundColor: Color(0xFFE6F5F1),
            child: Icon(Icons.person_rounded, color: _green, size: 22),
          ),
        ),
      ],
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({
    required this.label,
    required this.amount,
    required this.caption,
    required this.color,
  });

  final String label;
  final String amount;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -35,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .045),
              ),
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Image.asset(
                  _logoAsset,
                  width: 82,
                  height: 70,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: _mint,
                    size: 54,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(color: _mint, fontSize: 12),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        amount,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.4,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        caption,
                        style: const TextStyle(color: _mint, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing, this.onTrailingTap});

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _navy,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (trailing != null)
          InkWell(
            onTap: onTrailingTap,
            child: Text(
              trailing!,
              style: const TextStyle(
                color: _green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickAddRow extends StatelessWidget {
  const _QuickAddRow({required this.onTap});

  final ValueChanged<String> onTap;

  static const _actions = [
    _QuickAction('Food', Icons.restaurant_rounded),
    _QuickAction('Transpo', Icons.directions_bus_rounded),
    _QuickAction('Media', Icons.play_circle_fill_rounded),
    _QuickAction('Shopping', Icons.shopping_bag_rounded),
    _QuickAction('Bills', Icons.receipt_long_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final action in _actions)
          Expanded(
            child: InkWell(
              onTap: () => onTap(action.label),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  children: [
                    Icon(action.icon, color: _navy, size: 21),
                    const SizedBox(height: 4),
                    Text(
                      action.label,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 9, color: _navy),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickAction {
  const _QuickAction(this.label, this.icon);

  final String label;
  final IconData icon;
}

class WalletScreen extends StatelessWidget {
  const WalletScreen({
    required this.balances,
    required this.onTransfer,
    super.key,
  });

  final Map<String, double> balances;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
      children: [
        const _PageHeading(title: 'My Wallet'),
        const SizedBox(height: 18),
        _WalletBalanceCard(
          title: 'Cash Wallet',
          amount: _formatPeso(balances['Cash Wallet']!),
          caption: 'Available balance',
          color: Color(0xFF0B3C31),
          icon: Icons.account_balance_wallet_rounded,
          onTap: () => _showWalletDetails(
            context,
            'Cash Wallet',
            balances['Cash Wallet']!,
          ),
        ),
        const SizedBox(height: 13),
        _WalletBalanceCard(
          title: 'E-wallet',
          amount: _formatPeso(balances['E-wallet']!),
          caption: 'GCash balance',
          color: Color(0xFF28103C),
          icon: Icons.account_balance_wallet_outlined,
          badge: 'GCash',
          onTap: () => _showWalletDetails(
            context,
            'E-wallet (GCash)',
            balances['E-wallet']!,
          ),
        ),
        const SizedBox(height: 13),
        _SavingsCard(
          balance: balances['Savings']!,
          onTap: () => _showWalletDetails(
            context,
            'Savings',
            balances['Savings']!,
            subtitle: 'Savings goal: ₱20,000.00',
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton(
          onPressed: onTransfer,
          style: OutlinedButton.styleFrom(
            foregroundColor: _navy,
            side: const BorderSide(color: _navy),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('Transfer Between Wallets'),
        ),
        const SizedBox(height: 22),
        const _SectionTitle(title: 'Wallet Breakdown & Limits'),
        const SizedBox(height: 10),
        _WalletBreakdownCard(balances: balances),
      ],
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({
    required this.title,
    required this.amount,
    required this.caption,
    required this.color,
    required this.icon,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String amount;
  final String caption;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 143,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(color: _mint, fontSize: 12),
                    ),
                  ),
                  if (badge != null)
                    Text(
                      badge!,
                      style: const TextStyle(
                        color: Color(0xFF4E9FFF),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else
                    Icon(icon, color: _mint, size: 22),
                ],
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.4,
                ),
              ),
              Text(caption, style: const TextStyle(color: _mint, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavingsCard extends StatelessWidget {
  const _SavingsCard({required this.balance, required this.onTap});

  final double balance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 143,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF16345E),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Savings', style: TextStyle(color: _mint, fontSize: 12)),
            Text(
              _formatPeso(balance),
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              children: [
                const Text(
                  'Target: ₱20,000',
                  style: TextStyle(color: _mint, fontSize: 11),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (balance / 20000).clamp(0, 1),
                      minHeight: 7,
                      color: _mint,
                      backgroundColor: Color(0xFF0B2547),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  '${((balance / 20000).clamp(0, 1) * 100).round()}%',
                  style: const TextStyle(color: _mint, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletBreakdownCard extends StatelessWidget {
  const _WalletBreakdownCard({required this.balances});

  final Map<String, double> balances;

  static const _wallets = ['Cash Wallet', 'E-wallet', 'Savings'];
  static const _colors = [_green, Color(0xFF4C8EB8), Color(0xFFE3A64E)];

  @override
  Widget build(BuildContext context) {
    final total = balances.values.fold<double>(
      0,
      (sum, amount) => sum + amount,
    );
    return _SurfaceCard(
      child: Column(
        children: [
          for (var index = 0; index < _wallets.length; index++) ...[
            if (index > 0) const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final wallet = _wallets[index];
                final balance = balances[wallet]!;
                final share = total == 0 ? 0.0 : balance / total;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showWalletDetails(context, wallet, balance),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 82,
                            child: Text(
                              wallet,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: share,
                                minHeight: 8,
                                color: _colors[index],
                                backgroundColor: _line,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatPeso(balance),
                            style: const TextStyle(color: _muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class WalletTransferScreen extends StatefulWidget {
  const WalletTransferScreen({
    required this.balances,
    required this.onCancel,
    required this.onTransfer,
    super.key,
  });

  final Map<String, double> balances;
  final VoidCallback onCancel;
  final Future<void> Function(String from, String to, double amount) onTransfer;

  @override
  State<WalletTransferScreen> createState() => _WalletTransferScreenState();
}

class _WalletTransferScreenState extends State<WalletTransferScreen> {
  static const _wallets = ['Cash Wallet', 'E-wallet', 'Savings'];

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _fromWallet = 'Cash Wallet';
  String _toWallet = 'E-wallet';

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: widget.onCancel,
              tooltip: 'Back to wallet',
              icon: const Icon(Icons.arrow_back_rounded, color: _navy),
            ),
            const Expanded(
              child: _PageHeading(title: 'Transfer Between Wallets'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Move money between your wallets.',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWalletField(
                label: 'From wallet',
                selectedWallet: _fromWallet,
                onChanged: (wallet) {
                  setState(() {
                    _fromWallet = wallet;
                    if (_fromWallet == _toWallet) {
                      _toWallet = _wallets.firstWhere(
                        (candidate) => candidate != wallet,
                      );
                    }
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: IconButton.filledTonal(
                    tooltip: 'Swap wallets',
                    onPressed: _swapWallets,
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                ),
              ),
              _buildWalletField(
                label: 'To wallet',
                selectedWallet: _toWallet,
                onChanged: (wallet) {
                  setState(() {
                    _toWallet = wallet;
                    if (_fromWallet == _toWallet) {
                      _fromWallet = _wallets.firstWhere(
                        (candidate) => candidate != wallet,
                      );
                    }
                  });
                },
              ),
              const SizedBox(height: 7),
              Text(
                'Available: ${_formatPeso(widget.balances[_fromWallet]!)}',
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 20),
              const Text(
                'Amount',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  prefixText: '₱ ',
                  hintText: '0.00',
                ),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  if (amount == null || !amount.isFinite || amount <= 0) {
                    return 'Enter an amount greater than zero';
                  }
                  if (amount > widget.balances[_fromWallet]!) {
                    return 'Amount exceeds the available balance';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submitTransfer,
                style: FilledButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.swap_horiz_rounded),
                label: const Text('Transfer'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWalletField({
    required String label,
    required String selectedWallet,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: selectedWallet,
          decoration: const InputDecoration(isDense: true),
          items: [
            for (final wallet in _wallets)
              DropdownMenuItem(value: wallet, child: Text(wallet)),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ],
    );
  }

  void _swapWallets() {
    setState(() {
      final previousFrom = _fromWallet;
      _fromWallet = _toWallet;
      _toWallet = previousFrom;
    });
  }

  Future<void> _submitTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.onTransfer(
      _fromWallet,
      _toWallet,
      double.parse(_amountController.text.trim()),
    );
  }
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    required this.onExit,
    required this.onSave,
    required this.balances,
    required this.initialExpenseCategory,
    super.key,
  });

  final VoidCallback onExit;
  final Map<String, double> balances;
  final String initialExpenseCategory;
  final Future<void> Function({
    required String title,
    required String category,
    required String wallet,
    required double amount,
    required bool isIncome,
    required DateTime date,
  })
  onSave;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  bool _isIncome = false;
  String _amount = '0.00';
  final _amountController = TextEditingController(text: '0.00');
  late String _selectedCategory;
  String _selectedWallet = 'Cash Wallet';
  DateTime _selectedDate = DateTime.now();
  final _noteController = TextEditingController();

  static const _expenseOptions = [
    _QuickAction('Food', Icons.restaurant_rounded),
    _QuickAction('Transpo', Icons.directions_bus_rounded),
    _QuickAction('Media', Icons.movie_rounded),
    _QuickAction('Shopping', Icons.shopping_bag_rounded),
    _QuickAction('Bills', Icons.receipt_long_rounded),
    _QuickAction('Others', Icons.add_box_rounded),
  ];
  static const _incomeOptions = [
    _QuickAction('Allowance', Icons.payments_outlined),
    _QuickAction('Salary', Icons.work_outline_rounded),
    _QuickAction('Freelance', Icons.laptop_mac_rounded),
    _QuickAction('Gift', Icons.card_giftcard_rounded),
    _QuickAction('Others', Icons.add_box_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        _expenseOptions.any(
          (option) => option.label == widget.initialExpenseCategory,
        )
        ? widget.initialExpenseCategory
        : 'Food';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _isIncome ? _incomeOptions : _expenseOptions;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 28),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: widget.onExit,
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded, color: _navy),
            ),
            Expanded(
              child: Text(
                _isIncome ? 'Add Income' : 'Add Transaction',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _navy),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              _TypeChoice(
                label: 'Expenses',
                selected: !_isIncome,
                onTap: () => _setType(false),
              ),
              _TypeChoice(
                label: 'Income',
                selected: _isIncome,
                onTap: () => _setType(true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '${_isIncome ? '+' : '-'} ₱$_amount',
            style: const TextStyle(
              color: _navy,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            for (final amount
                in (_isIncome
                    ? ['₱200', '₱500', '₱1,000', '₱1,500', '₱5,000']
                    : ['₱20', '₱50', '₱100', '₱150', '₱500']))
              Expanded(
                child: Center(
                  child: _AmountChip(
                    label: amount,
                    onTap: () => setState(() {
                      _amount = amount.replaceAll('₱', '').replaceAll(',', '');
                      _amountController.text = _amount;
                    }),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Custom amount',
            prefixText: '₱ ',
            isDense: true,
          ),
          onChanged: (value) => setState(() {
            final amount = double.tryParse(value);
            _amount = amount == null ? value : amount.toStringAsFixed(2);
          }),
        ),
        const SizedBox(height: 21),
        Text(
          _isIncome ? 'Source' : 'Category',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final option in categories)
              Expanded(
                child: _CategoryChoice(
                  action: option,
                  selected: option.label == _selectedCategory,
                  onTap: () => setState(() => _selectedCategory = option.label),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Wallet',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: _selectedWallet,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
          items: const [
            DropdownMenuItem(value: 'Cash Wallet', child: Text('Cash Wallet')),
            DropdownMenuItem(
              value: 'E-wallet',
              child: Text('E-wallet (GCash)'),
            ),
            DropdownMenuItem(value: 'Savings', child: Text('Savings')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _selectedWallet = value);
          },
        ),
        const SizedBox(height: 18),
        const Text.rich(
          TextSpan(
            text: 'Note ',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            children: [
              TextSpan(
                text: '(Optional)',
                style: TextStyle(fontWeight: FontWeight.normal),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _noteController,
          decoration: const InputDecoration(isDense: true),
        ),
        const SizedBox(height: 17),
        const Text(
          'Date',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 7),
        OutlinedButton.icon(
          onPressed: _selectDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 17),
          label: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              MaterialLocalizations.of(context).formatMediumDate(_selectedDate),
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: _navy,
            alignment: Alignment.centerLeft,
            side: const BorderSide(color: _muted),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
        const SizedBox(height: 13),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(_isIncome ? 'Save Income' : 'Save Transaction'),
        ),
      ],
    );
  }

  void _setType(bool income) {
    setState(() {
      _isIncome = income;
      _selectedCategory = income ? 'Allowance' : 'Food';
      _amount = '0.00';
      _amountController.text = _amount;
    });
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (selectedDate != null) {
      setState(() => _selectedDate = selectedDate);
    }
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || !amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an amount greater than zero.')),
      );
      return;
    }
    if (!_isIncome && amount > widget.balances[_selectedWallet]!) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Not enough funds in $_selectedWallet.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final note = _noteController.text.trim();
    FocusScope.of(context).unfocus();
    await widget.onSave(
      title: note.isEmpty ? _selectedCategory : note,
      category: _selectedCategory,
      wallet: _selectedWallet,
      amount: amount,
      isIncome: _isIncome,
      date: _selectedDate,
    );
  }
}

class _TypeChoice extends StatelessWidget {
  const _TypeChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _navy : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _navy,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  const _AmountChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _navy,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x330D223D),
              blurRadius: 3,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: _mint,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.action,
    required this.selected,
    required this.onTap,
  });

  final _QuickAction action;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 1),
        child: Column(
          children: [
            Icon(action.icon, size: 22, color: selected ? _green : _navy),
            const SizedBox(height: 4),
            Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? _green : _navy,
                fontSize: 9,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _notifications = [
    _Notification(
      'Budget Alert !',
      'You’ve spent 25% of your food budget for December.',
      '2h ago',
      Icons.notifications_active_rounded,
      true,
    ),
    _Notification(
      'Weekly Summary',
      'Your spending report for Nov 1 - Nov 30 is ready. View it now.',
      '10h ago',
      Icons.insights_rounded,
      false,
    ),
    _Notification(
      'Bill Reminder',
      'Your “Netflix” bill of ₱169.00 is due tomorrow.',
      '2d ago',
      Icons.calendar_month_rounded,
      false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
      children: [
        Row(
          children: [
            const Expanded(child: _PageHeading(title: 'Notification')),
            TextButton(
              onPressed: () => setState(() {
                for (final notification in _notifications) {
                  notification.isUnread = false;
                }
              }),
              child: const Text(
                'Mark all read',
                style: TextStyle(color: _green, fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final notification in _notifications) ...[
          _NotificationCard(
            notification: notification,
            onTap: () => _showNotification(notification),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 26),
        const Center(
          child: Text(
            'No more notifications',
            style: TextStyle(color: _muted, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Future<void> _showNotification(_Notification notification) async {
    setState(() => notification.isUnread = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.title),
        content: Text(notification.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _Notification {
  _Notification(this.title, this.message, this.time, this.icon, this.isUnread);

  final String title;
  final String message;
  final String time;
  final IconData icon;
  bool isUnread;
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final _Notification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: notification.isUnread ? const Color(0xFF58BFFF) : _line,
              width: notification.isUnread ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x100D223D),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: const Color(0xFFE6F5F1),
                child: Icon(notification.icon, color: _navy, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: const TextStyle(fontSize: 11, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Column(
                children: [
                  Text(
                    notification.time,
                    style: const TextStyle(color: _muted, fontSize: 9),
                  ),
                  if (notification.isUnread)
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: CircleAvatar(radius: 3, backgroundColor: _green),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryScreen extends StatefulWidget {
  const _HistoryScreen({
    required this.transactions,
    required this.onProfile,
    required this.onTransactionTap,
  });

  final List<_Transaction> transactions;
  final VoidCallback onProfile;
  final ValueChanged<_Transaction> onTransactionTap;

  @override
  State<_HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<_HistoryScreen> {
  String _filter = 'All';
  final _searchController = TextEditingController();
  static const _filters = [
    'All',
    'Expenses',
    'Income',
    'Food',
    'Transportation',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredTransactions = widget.transactions.where((transaction) {
      final matchesQuery =
          query.isEmpty ||
          transaction.title.toLowerCase().contains(query) ||
          transaction.wallet.toLowerCase().contains(query) ||
          transaction.amount.toLowerCase().contains(query);
      final title = transaction.title.toLowerCase();
      final category = (transaction.category ?? transaction.title)
          .toLowerCase();
      final matchesFilter = switch (_filter) {
        'Expenses' => !transaction.isIncome && !transaction.isTransfer,
        'Income' => transaction.isIncome,
        'Food' => category.contains('food'),
        'Transportation' =>
          category.contains('transpo') ||
              title.contains('commute') ||
              title.contains('angkas') ||
              title.contains('transpo') ||
              title.contains('transfer'),
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      children: [
        Row(
          children: [
            const Expanded(child: _PageHeading(title: 'History')),
            IconButton(
              onPressed: widget.onProfile,
              tooltip: 'Profile',
              icon: const Icon(Icons.person_rounded, color: _green),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search Transactions',
            hintStyle: const TextStyle(color: _muted, fontSize: 12),
            prefixIcon: const Icon(Icons.search_rounded, size: 19),
            filled: true,
            fillColor: const Color(0xFFF0F3F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 11),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in _filters)
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    labelStyle: TextStyle(
                      fontSize: 10,
                      color: _filter == filter ? Colors.white : _navy,
                    ),
                    backgroundColor: const Color(0xFFEAF2F0),
                    selectedColor: _navy,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        if (filteredTransactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 42),
            child: Center(
              child: Text(
                'No matching transactions',
                style: TextStyle(color: _muted),
              ),
            ),
          )
        else
          _TransactionList(
            compact: false,
            items: filteredTransactions,
            onTap: widget.onTransactionTap,
          ),
      ],
    );
  }
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({
    required this.compact,
    required this.items,
    this.onTap,
  });

  final bool compact;
  final List<_Transaction> items;
  final ValueChanged<_Transaction>? onTap;

  static const sampleItems = [
    _Transaction(
      'Commute',
      'Cash Wallet',
      '-₱150.00',
      Icons.directions_bus_rounded,
      Color(0xFF56A6B0),
      'Today',
    ),
    _Transaction(
      'Food',
      'E-wallet',
      '-₱129.00',
      Icons.restaurant_rounded,
      Color(0xFF66B6A6),
      'Today',
    ),
    _Transaction(
      'Netflix',
      'E-wallet',
      '-₱169.00',
      Icons.movie_rounded,
      Color(0xFF64B6A7),
      'Yesterday',
    ),
    _Transaction(
      'Allowance',
      'Cash Wallet',
      '+₱5,000.00',
      Icons.payments_outlined,
      Color(0xFF5BAFA8),
      '12/1/26',
      isIncome: true,
    ),
    _Transaction(
      'Food',
      'Cash Wallet',
      '-₱300.00',
      Icons.restaurant_rounded,
      Color(0xFF64B6A7),
      '11/05/26',
    ),
    _Transaction(
      'Angkas',
      'E-wallet',
      '-₱268.00',
      Icons.directions_bus_rounded,
      Color(0xFF64B6A7),
      '11/05/26',
    ),
    _Transaction(
      'Water Bill',
      'E-wallet',
      '-₱400.00',
      Icons.receipt_long_rounded,
      Color(0xFF64B6A7),
      '10/30/26',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visibleItems = compact ? items.take(2).toList() : items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < visibleItems.length; index++) ...[
          if (!compact &&
              (index == 0 ||
                  visibleItems[index].group != visibleItems[index - 1].group))
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(
                visibleItems[index].group,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          _TransactionCard(
            item: visibleItems[index],
            compact: compact,
            onTap: onTap == null ? null : () => onTap!(visibleItems[index]),
          ),
          SizedBox(height: compact ? 7 : 9),
        ],
      ],
    );
  }
}

class _Transaction {
  const _Transaction(
    this.title,
    this.wallet,
    this.amount,
    this.icon,
    this.color,
    this.group, {
    this.isIncome = false,
    this.managed = false,
    this.isTransfer = false,
    this.transferTo,
    this.category,
  });

  final String title;
  final String wallet;
  final String amount;
  final IconData icon;
  final Color color;
  final String group;
  final bool isIncome;
  final bool managed;
  final bool isTransfer;
  final String? transferTo;
  final String? category;
}

class _TransactionEditDialog extends StatefulWidget {
  const _TransactionEditDialog({required this.transaction});

  final _Transaction transaction;

  @override
  State<_TransactionEditDialog> createState() => _TransactionEditDialogState();
}

class _TransactionEditDialogState extends State<_TransactionEditDialog> {
  late final _titleController = TextEditingController(
    text: widget.transaction.title,
  );
  late final _amountController = TextEditingController(
    text: _transactionAmount(widget.transaction).toStringAsFixed(2),
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    return AlertDialog(
      title: const Text('Edit transaction'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a description'
                  : null,
            ),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount'),
              validator: (value) {
                final amount = double.tryParse(value ?? '');
                return amount == null || amount <= 0
                    ? 'Enter a valid amount'
                    : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final amount = double.parse(_amountController.text);
            Navigator.pop(
              context,
              _Transaction(
                _titleController.text.trim(),
                transaction.wallet,
                '${transaction.isIncome ? '+' : '-'}${_formatPeso(amount)}',
                _transactionIcon(transaction.category ?? _titleController.text),
                transaction.color,
                transaction.group,
                isIncome: transaction.isIncome,
                managed: transaction.managed,
                category: transaction.category,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.item,
    required this.compact,
    this.onTap,
  });

  final _Transaction item;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            boxShadow: const [
              BoxShadow(
                color: Color(0x19000000),
                blurRadius: 3,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 29 : 37,
                height: compact ? 29 : 37,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(item.icon, color: _navy, size: compact ? 17 : 21),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: _navy,
                        fontSize: compact ? 12 : 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.wallet,
                      style: const TextStyle(color: _muted, fontSize: 9),
                    ),
                  ],
                ),
              ),
              Text(
                item.amount,
                style: TextStyle(
                  color: item.isIncome ? _green : _navy,
                  fontSize: compact ? 10 : 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalysisCard extends StatelessWidget {
  const _AnalysisCard({
    required this.title,
    required this.subtitle,
    required this.values,
    required this.labels,
    required this.amount,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<double> values;
  final List<String> labels;
  final String amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: _SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(color: _muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    amount,
                    style: const TextStyle(
                      color: _green,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: 50,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final value in values)
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 14,
                            height: 10 + value * 40,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: _green.withValues(
                                alpha: .35 + value * .55,
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final label in labels)
                    Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 8),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.onBack,
    required this.onLogout,
    required this.name,
    required this.username,
    required this.currency,
    required this.monthlyBudget,
    required this.pinEnabled,
    required this.totalBalance,
    required this.entryCount,
    required this.onProfileChanged,
    required this.onBudgetChanged,
    required this.onPinChanged,
    required this.onReset,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onLogout;
  final String name;
  final String username;
  final String currency;
  final double monthlyBudget;
  final bool pinEnabled;
  final double totalBalance;
  final int entryCount;
  final Future<void> Function((String, String)) onProfileChanged;
  final Future<void> Function(double) onBudgetChanged;
  final Future<void> Function(bool) onPinChanged;
  final Future<void> Function() onReset;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: onBack,
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFE6F5F1),
                child: Icon(Icons.person_rounded, color: _green, size: 32),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '@$username',
                      style: const TextStyle(color: _mint, fontSize: 11),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _editProfile(context),
                child: const Text('Edit Profile'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _ProfileSummary(
          totalBalance: _formatPeso(totalBalance),
          entryCount: '$entryCount',
        ),
        const SizedBox(height: 22),
        const _SectionTitle(title: 'Accounts & Budgets'),
        const SizedBox(height: 8),
        _ProfileMenuCard(
          items: [
            ('Default Currency', currency),
            ('Monthly Budget Limit', _formatPeso(monthlyBudget)),
            ('Change Password', '••••••'),
          ],
          onItemTap: (index) {
            switch (index) {
              case 0:
                _selectCurrency(context);
              case 1:
                _editBudget(context);
              case 2:
                _changePassword(context);
            }
          },
        ),
        const SizedBox(height: 18),
        const _SectionTitle(title: 'Preference & Data'),
        const SizedBox(height: 8),
        _ProfileMenuCard(
          items: [
            ('Security & App PIN', pinEnabled ? 'Enabled' : 'Disabled'),
            ('About GoBudget v1.0', '›'),
            ('Reset Local Data', '›'),
          ],
          onItemTap: (index) {
            switch (index) {
              case 0:
                _togglePin(context);
              case 1:
                _showAbout(context);
              case 2:
                _confirmReset(context);
            }
          },
          lastIsDestructive: true,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: onLogout,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB63F45),
            foregroundColor: Colors.white,
          ),
          child: const Text('Log Out'),
        ),
      ],
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => _EditProfileDialog(name: name, username: username),
    );
    if (result != null) await onProfileChanged(result);
  }

  Future<void> _selectCurrency(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Currency'),
        content: const Text(
          'This prototype currently supports Philippine Peso only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _togglePin(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security & App PIN'),
        content: Text(
          '${pinEnabled ? 'The demo PIN preference is enabled.' : 'The demo PIN preference is disabled.'} '
          'This prototype does not enforce a PIN lock.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, !pinEnabled),
            child: Text(pinEnabled ? 'Disable' : 'Enable'),
          ),
        ],
      ),
    );
    if (result != null) await onPinChanged(result);
  }

  Future<void> _editBudget(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _ProfileTextEditor(
        title: 'Monthly Budget Limit',
        label: 'Amount',
        initialValue: monthlyBudget.toStringAsFixed(2),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        prefixText: '₱ ',
        validator: (value) {
          final amount = double.tryParse(value ?? '');
          return amount == null || amount <= 0
              ? 'Enter a positive amount'
              : null;
        },
      ),
    );
    final amount = double.tryParse(result ?? '');
    if (amount != null && amount > 0) await onBudgetChanged(amount);
  }

  Future<void> _changePassword(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: const Text(
          'Password changes will be available when account authentication is connected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset sample data?'),
        content: const Text(
          'This restores the original demo wallets and history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) await onReset();
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'GoBudget',
      applicationVersion: '1.0',
      applicationLegalese: 'A personal budgeting demo app.',
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.name, required this.username});

  final String name;
  final String username;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final _nameController = TextEditingController(text: widget.name);
  late final _usernameController = TextEditingController(text: widget.username);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFDCEBE9),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Profile',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 17),
                Center(
                  child: SizedBox(
                    width: 116,
                    height: 116,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 116,
                          height: 116,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFE6F5F1),
                            border: Border.all(color: _muted, width: .8),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: _muted,
                            size: 58,
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: 1,
                          child: Material(
                            color: _mint,
                            shape: const CircleBorder(),
                            child: IconButton(
                              onPressed: _showPhotoNotice,
                              tooltip: 'Change profile photo',
                              icon: const Icon(
                                Icons.camera_alt_rounded,
                                color: _green,
                                size: 17,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 27),
                _ProfileEditField(
                  label: 'Name',
                  controller: _nameController,
                  capitalization: TextCapitalization.words,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your name'
                      : null,
                ),
                const SizedBox(height: 13),
                _ProfileEditField(
                  label: 'Username',
                  controller: _usernameController,
                  validator: (value) {
                    final username = (value ?? '').trim().replaceFirst(
                      RegExp(r'^@'),
                      '',
                    );
                    if (username.isEmpty) return 'Enter a username';
                    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
                      return 'Use letters, numbers, and underscores';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF666666),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(42),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: _navy,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(42),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final username = _usernameController.text.trim().replaceFirst(
      RegExp(r'^@'),
      '',
    );
    Navigator.pop(context, (_nameController.text.trim(), username));
  }

  void _showPhotoNotice() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile photo'),
        content: const Text(
          'Choosing a photo will be available when image upload is added.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ProfileEditField extends StatelessWidget {
  const _ProfileEditField({
    required this.label,
    required this.controller,
    this.capitalization = TextCapitalization.none,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final TextCapitalization capitalization;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 66,
          child: Text(
            label,
            style: const TextStyle(
              color: _navy,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: controller,
            textCapitalization: capitalization,
            validator: validator,
            style: const TextStyle(color: _navy, fontSize: 12),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: const BorderSide(color: _green, width: 1.2),
              ),
              errorStyle: const TextStyle(fontSize: 9),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileTextEditor extends StatefulWidget {
  const _ProfileTextEditor({
    required this.title,
    required this.label,
    required this.initialValue,
    this.keyboardType,
    this.prefixText,
    this.validator,
  });

  final String title;
  final String label;
  final String initialValue;
  final TextInputType? keyboardType;
  final String? prefixText;
  final String? Function(String?)? validator;

  @override
  State<_ProfileTextEditor> createState() => _ProfileTextEditorState();
}

class _ProfileTextEditorState extends State<_ProfileTextEditor> {
  late final _controller = TextEditingController(text: widget.initialValue);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          keyboardType: widget.keyboardType,
          decoration: InputDecoration(
            labelText: widget.label,
            prefixText: widget.prefixText,
          ),
          validator:
              widget.validator ??
              (value) => value == null || value.trim().isEmpty
                  ? 'Enter a value'
                  : null,
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      buttonPadding: EdgeInsets.zero,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, _controller.text.trim());
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.totalBalance, required this.entryCount});

  final String totalBalance;
  final String entryCount;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ProfileStat(value: '3', label: 'Wallets'),
          _ProfileStat(value: totalBalance, label: 'Total Balance'),
          _ProfileStat(value: entryCount, label: 'Entries'),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
      ],
    );
  }
}

class _ProfileMenuCard extends StatelessWidget {
  const _ProfileMenuCard({
    required this.items,
    required this.onItemTap,
    this.lastIsDestructive = false,
  });

  final List<(String, String)> items;
  final ValueChanged<int> onItemTap;
  final bool lastIsDestructive;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            InkWell(
              onTap: () => onItemTap(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        items[index].$1,
                        style: TextStyle(
                          color: lastIsDestructive && index == items.length - 1
                              ? const Color(0xFFB63F45)
                              : _navy,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Text(
                      items[index].$2,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: _navy,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ),
            if (index < items.length - 1)
              const Divider(height: 1, color: _line),
          ],
        ],
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: _navy, fontWeight: FontWeight.w800),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C0D223D),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

void _showSocialSignInMessage(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Social sign-in'),
      content: const Text(
        'Social sign-in needs an authentication provider before it can be enabled.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void _showPolicy(BuildContext context, String title) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(
        '$title details for this GoBudget prototype. Data entered in the app '
        'stays in memory for this session and is not sent to a service.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void _showAnalysisDetails(
  BuildContext context,
  String title,
  String amount,
  String description,
) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text('$description Total shown: $amount.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Future<void> _showWalletDetails(
  BuildContext context,
  String title,
  double balance, {
  String? subtitle,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatPeso(balance),
            style: const TextStyle(
              color: _navy,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle ?? 'Available balance',
            style: const TextStyle(color: _muted),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

String _formatPeso(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '₱$whole.${parts[1]}';
}

double _transactionAmount(_Transaction transaction) {
  return double.parse(transaction.amount.replaceAll(RegExp(r'[^0-9.]'), ''));
}

IconData _transactionIcon(String title) {
  final normalized = title.toLowerCase();
  if (normalized.contains('food')) return Icons.restaurant_rounded;
  if (normalized.contains('transpo') ||
      normalized.contains('commute') ||
      normalized.contains('angkas')) {
    return Icons.directions_bus_rounded;
  }
  if (normalized.contains('bill')) return Icons.receipt_long_rounded;
  if (normalized.contains('shop')) return Icons.shopping_bag_rounded;
  if (normalized.contains('media') || normalized.contains('netflix')) {
    return Icons.movie_rounded;
  }
  return Icons.payments_outlined;
}

String _dateGroup(DateTime date) {
  final today = DateUtils.dateOnly(DateTime.now());
  final selectedDate = DateUtils.dateOnly(date);
  if (selectedDate == today) {
    return 'Today';
  }
  if (selectedDate == today.subtract(const Duration(days: 1))) {
    return 'Yesterday';
  }
  return '${date.month}/${date.day}/${date.year}';
}
