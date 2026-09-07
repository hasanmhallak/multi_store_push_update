import 'package:flutter/material.dart';
import 'package:multi_store_push_update/multi_store_push_update.dart';
import 'package:version/version.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final MultiStorePushUpdate _plugin = MultiStorePushUpdate();
  String _provider = 'resolving…';
  String _status = 'idle';

  @override
  void initState() {
    super.initState();
    _plugin.onTokenChange.listen((PushToken token) {
      if (!mounted) {
        return;
      }
      setState(() {
        _status =
            'token updated (${token.provider.name}, len=${token.value.length})';
      });
    });
    _plugin.onForegroundMessage.listen((PushMessage message) {
      if (!mounted) {
        return;
      }
      setState(() {
        _status = 'foreground message id=${message.id ?? 'none'}';
      });
    });
    _plugin.onNotificationOpen.listen((PushMessage message) {
      if (!mounted) {
        return;
      }
      setState(() {
        _status = 'notification open id=${message.id ?? 'none'}';
      });
    });
    _loadProvider();
  }

  Future<void> _loadProvider() async {
    try {
      final PushProvider provider = await _plugin.compiledProvider();
      if (!mounted) {
        return;
      }
      setState(() => _provider = provider.name);
    } on PluginException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _provider = error.code.name);
    }
  }

  Future<void> _requestPermission() async {
    try {
      final PushPermissionStatus status = await _plugin.requestPermission();
      setState(() => _status = 'permission ${status.name}');
    } on PluginException catch (error) {
      setState(() => _status = error.message);
    }
  }

  Future<void> _readToken() async {
    try {
      final PushToken? token = await _plugin.getToken();
      setState(() {
        _status = token == null
            ? 'no token'
            : 'token present (${token.provider.name}, len=${token.value.length})';
      });
    } on PluginException catch (error) {
      setState(() => _status = error.message);
    }
  }

  Future<void> _checkUpdate() async {
    try {
      final StoreVersionInfo? info = await _plugin.checkForUpdate(
        installedVersion: Version(1, 0, 0),
      );
      setState(() {
        _status = info == null
            ? 'no store update'
            : 'store ${info.storeVersion} critical=${info.isCriticalUpdate}';
      });
    } on PluginException catch (error) {
      setState(() => _status = error.message);
    }
  }

  @override
  void dispose() {
    _plugin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('multi_store_push_update')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Compiled provider: $_provider'),
              const SizedBox(height: 8),
              Text('Status: $_status'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ElevatedButton(
                    onPressed: _requestPermission,
                    child: const Text('Permission'),
                  ),
                  ElevatedButton(
                    onPressed: _readToken,
                    child: const Text('Token'),
                  ),
                  ElevatedButton(
                    onPressed: _checkUpdate,
                    child: const Text('Store update'),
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
