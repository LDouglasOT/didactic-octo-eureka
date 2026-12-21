import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Account nicknames, saved per account number.
/// Every widget listening to [watch] updates as soon as a name is saved.
class NicknameStore {
  static final _names = <String, ValueNotifier<String>>{};

  static String _key(String number) => 'nickname_$number';

  static ValueNotifier<String> watch(String number, String fallback) {
    return _names.putIfAbsent(number, () {
      final notifier = ValueNotifier(fallback);
      _load(number, notifier, fallback);
      return notifier;
    });
  }

  static Future<void> _load(
    String number,
    ValueNotifier<String> notifier,
    String fallback,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key(number));
    // Don't overwrite a name saved while we were still loading.
    if (saved != null && notifier.value == fallback) notifier.value = saved;
  }

  static Future<bool> save(String number, String name) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_key(number), name);
    if (ok) watch(number, name).value = name;
    return ok;
  }
}

class NicknamePage extends StatefulWidget {
  const NicknamePage({super.key, required this.number, required this.current});

  final String number, current;

  @override
  State<NicknamePage> createState() => _NicknamePageState();
}

class _NicknamePageState extends State<NicknamePage> {
  static const _bg = Color(0xFF161D23);
  static const _muted = Color(0xFF8A96A0);
  static const _yellow = Color(0xFFFFDE02);
  static const _maxLength = 36;
  static final _blocked = RegExp(r'''[<>"'“”‘’&?^*#@]''');

  late final _controller = TextEditingController(text: widget.current);
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);

    var ok = false;
    try {
      ok = await NicknameStore.save(widget.number, name);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nickname not saved. Try again.')),
      );
    }
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        centerTitle: false,
        titleSpacing: 8,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Nickname',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                cursorColor: Colors.white,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
                inputFormatters: [
                  FilteringTextInputFormatter.deny(_blocked),
                  LengthLimitingTextInputFormatter(_maxLength),
                ],
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.all(16),
                  enabledBorder: _border(const Color(0xFF434E48)),
                  focusedBorder: _border(_muted),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Text(
                      'Nicknames can\'t contain special characters: <>"\'&?^*#@',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_controller.text.length}/$_maxLength',
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                onPressed:
                    _controller.text.trim().isEmpty || _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: _yellow,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: _yellow.withValues(alpha: 0.35),
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  'Save changes',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}