import 'dart:async';

import 'package:flutter_voximplant/flutter_voximplant.dart';
import 'package:material_ui/material_ui.dart';

import 'login_credentials.dart';

Future<void> connectForLogin(Client client, Node node) async {
  final state = await client.state.first;
  if (state is! Disconnected) {
    await client.disconnect();
  }
  await client.connect(ConnectOptions(node: node));
}

Future<LoginData> _loginAfterRefresh(LoginCredentials saved) async {
  final tokens = await Client.instance.refreshTokens(
    username: saved.username,
    refreshToken: saved.refreshToken!,
  );
  return Client.instance.loginWithAccessToken(
    username: saved.username,
    accessToken: tokens.accessToken,
  );
}

Future<void> _storeLogin({
  required String username,
  required Node node,
  required LoginData data,
}) {
  return LoginCredentials.save(
    username: username,
    node: node,
    accessToken: data.tokens.accessToken,
    accessTokenLifetime: data.tokens.accessTokenLifetime,
    refreshToken: data.tokens.refreshToken,
    refreshTokenLifetime: data.tokens.refreshTokenLifetime,
    displayName: data.displayName,
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  VICore.ensurePlatformRegistered();
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_voximplant example',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _client = Client.instance;

  ClientState _state = const Disconnected(DisconnectReason.alreadyDisconnected);
  StreamSubscription<ClientState>? _stateSubscription;
  bool _busy = false;
  String? _username;
  String? _displayName;

  bool get _loggedIn => _state is LoggedIn;

  @override
  void initState() {
    super.initState();
    _stateSubscription = _client.state.listen((state) {
      if (!mounted) {
        return;
      }
      setState(() => _state = state);
    });
    unawaited(_restoreSession());
  }

  Future<void> _restoreSession() async {
    final saved = await LoginCredentials.load();
    if (!mounted ||
        saved == null ||
        (!saved.hasValidAccessToken && !saved.hasValidRefreshToken)) {
      return;
    }
    setState(() => _busy = true);
    try {
      await connectForLogin(_client, saved.node);
      final data = saved.hasValidAccessToken
          ? await _client.loginWithAccessToken(
              username: saved.username,
              accessToken: saved.accessToken!,
            )
          : await _loginAfterRefresh(saved);
      await _storeLogin(username: saved.username, node: saved.node, data: data);
      if (!mounted) {
        return;
      }
      setState(() {
        _username = saved.username;
        _displayName = data.displayName;
      });
    } on ConnectionException catch (error) {
      _showError('Connect failed: ${error.code.name}');
    } on LoginException catch (error) {
      await LoginCredentials.clearTokens();
      _showError(
        error.message == null
            ? 'Login failed: ${error.code.name}'
            : 'Login failed: ${error.code.name} (${error.message})',
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    unawaited(_stateSubscription?.cancel());
    super.dispose();
  }

  Future<void> _openLogin() async {
    final result = await Navigator.of(context).push<LoginResult>(
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
    if (!mounted || result == null) {
      return;
    }
    setState(() {
      _username = result.username;
      _displayName = result.displayName;
    });
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text('The current session will be closed.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await _client.disconnect();
      await LoginCredentials.clearTokens();
      if (mounted) {
        setState(() {
          _username = null;
          _displayName = null;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onBanner = theme.colorScheme.onPrimaryContainer;
    final displayName = _displayName;
    final title = _loggedIn
        ? (displayName == null || displayName.isEmpty
              ? (_username ?? 'Logged in')
              : displayName)
        : 'Not logged in';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Material(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: onBanner,
                          ),
                        ),
                        if (_loggedIn && _username != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _username!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: onBanner,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : (_loggedIn ? _logout : _openLogin),
                    child: Text(_loggedIn ? 'Logout' : 'Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginResult {
  const LoginResult({required this.username, this.displayName});

  final String username;
  final String? displayName;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _client = Client.instance;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  Node _node = Node.node1;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCredentials());
  }

  Future<void> _loadCredentials() async {
    final saved = await LoginCredentials.load();
    if (!mounted) {
      return;
    }
    if (saved != null) {
      _usernameController.text = saved.username;
      _node = saved.node;
    }
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    setState(() => _busy = true);
    try {
      await connectForLogin(_client, _node);
      final data = await _client.loginWithPassword(
        username: username,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      await _storeLogin(username: username, node: _node, data: data);
      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pop(LoginResult(username: username, displayName: data.displayName));
    } on ConnectionException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connect failed: ${error.code.name}')),
      );
    } on LoginException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message == null
                ? 'Login failed: ${error.code.name}'
                : 'Login failed: ${error.code.name} (${error.message})',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<Node>(
                    initialValue: _node,
                    decoration: const InputDecoration(
                      labelText: 'Node',
                      border: OutlineInputBorder(),
                    ),
                    items: Node.values
                        .map(
                          (node) => DropdownMenuItem(
                            value: node,
                            child: Text(node.name),
                          ),
                        )
                        .toList(),
                    onChanged: _busy
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _node = value);
                            }
                          },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _usernameController,
                    enabled: !_busy,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                    autocorrect: false,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    enabled: !_busy,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _login,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Login'),
                  ),
                ],
              ),
            ),
    );
  }
}
