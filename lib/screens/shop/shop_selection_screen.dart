import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/errors/api_exception.dart';
import '../../models/shop.dart';
import '../../providers/auth_provider.dart';

class ShopSelectionScreen extends ConsumerStatefulWidget {
  final String targetRole; // 'admin' or 'tailor'

  const ShopSelectionScreen({super.key, required this.targetRole});

  @override
  ConsumerState<ShopSelectionScreen> createState() =>
      _ShopSelectionScreenState();
}

class _ShopSelectionScreenState extends ConsumerState<ShopSelectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Lookup tab
  final _codeCtrl = TextEditingController();
  bool _lookupLoading = false;
  String? _lookupError;

  // Register tab
  final _shopNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _adminUsernameCtrl = TextEditingController();
  final _adminPasswordCtrl = TextEditingController();
  bool _registerLoading = false;
  String? _registerError;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _codeCtrl.dispose();
    _shopNameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _adminUsernameCtrl.dispose();
    _adminPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookupShop() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _lookupLoading = true;
      _lookupError = null;
    });

    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.publicGet(ApiEndpoints.shopLookup(code));
      final shop = Shop.fromJson(data['shop'] as Map<String, dynamic>);

      await ref
          .read(authProvider.notifier)
          .setShop(shop.id, shop.shopCode, shop.shopName);

      if (mounted) {
        context.go('/${widget.targetRole}/login');
      }
    } on ApiException catch (e) {
      setState(() {
        _lookupError = e.message;
        _lookupLoading = false;
      });
    }
  }

  Future<void> _registerShop() async {
    final shopName = _shopNameCtrl.text.trim();
    final adminUsername = _adminUsernameCtrl.text.trim();
    final adminPassword = _adminPasswordCtrl.text;

    if (shopName.isEmpty || adminUsername.isEmpty || adminPassword.isEmpty) {
      setState(() => _registerError = 'Shop name, username, and password are required');
      return;
    }

    setState(() {
      _registerLoading = true;
      _registerError = null;
    });

    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.publicPost(ApiEndpoints.shopRegister, {
        'shopName': shopName,
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'adminUsername': adminUsername,
        'adminPassword': adminPassword,
      });

      final shop = Shop.fromJson(data['shop'] as Map<String, dynamic>);
      final authNotifier = ref.read(authProvider.notifier);

      // Save shop
      await authNotifier.setShop(shop.id, shop.shopCode, shop.shopName);

      // Auto-login with returned token
      await api.saveAdminToken(
        data['token'] as String,
        data['admin']['id'] as String,
        data['admin']['username'] as String,
      );

      // Update auth state directly
      // ignore: invalid_use_of_protected_member
      // We need to trigger a proper state update through login flow
      // Since we already have the token, just restore the session
      if (mounted) {
        // Show shop code dialog then navigate
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Shop Created!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Share this code with your team:'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Text(
                    shop.shopCode,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: shop.shopCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Shop code copied to clipboard!'),
                        duration: Duration(seconds: 2),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Shop Code'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Continue'),
              ),
            ],
          ),
        );

        if (mounted) {
          // Restore session to pick up the saved token
          ref.invalidate(authProvider);
          context.go('/admin/dashboard');
        }
      }
    } on ApiException catch (e) {
      setState(() {
        _registerError = e.message;
        _registerLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Shop'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Enter Shop Code'),
            Tab(text: 'Register New Shop'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildLookupTab(),
          _buildRegisterTab(),
        ],
      ),
    );
  }

  Widget _buildLookupTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          const Icon(Icons.store, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text(
            'Enter your shop code to continue',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _codeCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Shop Code',
              prefixIcon: Icon(Icons.vpn_key),
              border: OutlineInputBorder(),
              hintText: 'e.g. KHAN1234',
            ),
            onSubmitted: (_) => _lookupShop(),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _lookupLoading ? null : _lookupShop,
            icon: _lookupLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: const Text('Find Shop'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
          if (_lookupError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _lookupError!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRegisterTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Shop Details',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _shopNameCtrl,
            decoration: const InputDecoration(
              labelText: 'Shop Name *',
              prefixIcon: Icon(Icons.store),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              labelText: 'Address',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Shop Owner Account',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _adminUsernameCtrl,
            decoration: const InputDecoration(
              labelText: 'Shop Owner Username *',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _adminPasswordCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Shop Owner Password *',
              prefixIcon: Icon(Icons.lock),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _registerLoading ? null : _registerShop,
            icon: _registerLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.app_registration),
            label: const Text('Register Shop'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
          if (_registerError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _registerError!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}
