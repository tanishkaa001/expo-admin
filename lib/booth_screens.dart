import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'booth_model.dart';
import 'theme.dart';

final _db = FirebaseFirestore.instance;

// ───────────────────────── BOOTH LIST ─────────────────────────

class BoothListScreen extends StatefulWidget {
  const BoothListScreen({super.key});
  @override
  State<BoothListScreen> createState() => _BoothListScreenState();
}

class _BoothListScreenState extends State<BoothListScreen> {
  String _q = '';

  Future<void> _delete(Booth b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete booth?'),
        content: Text('${b.companyName} (${b.mac}) will be removed from the visitor map.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
    if (ok == true) await _db.collection('booths').doc(b.mac).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booths'),
        actions: [
          IconButton(
            tooltip: 'Visitors',
            icon: const Icon(Icons.people),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const VisitorsScreen())),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Booth'),
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const BoothFormScreen())),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: deco('Search company, booth or MAC', icon: Icons.search),
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _db.collection('booths').snapshots(),
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final booths = snap.data!.docs.map(Booth.fromDoc).where((b) {
                if (_q.isEmpty) return true;
                return b.companyName.toLowerCase().contains(_q) ||
                    b.boothNumber.toLowerCase().contains(_q) ||
                    b.mac.toLowerCase().contains(_q);
              }).toList()
                ..sort((a, b) => a.boothNumber.compareTo(b.boothNumber));

              if (booths.isEmpty) {
                return Center(
                    child: Text('No booths yet. Tap "Add Booth".',
                        style: ts(15, FontWeight.w600, AppColors.muted)));
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                itemCount: booths.length,
                itemBuilder: (_, i) {
                  final b = booths[i];
                  return Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColors.line)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: CircleAvatar(
                          backgroundColor: b.color,
                          child: Icon(b.icon, color: Colors.white)),
                      title: Text(b.companyName.isEmpty ? '(no name)' : b.companyName,
                          style: ts(16, FontWeight.w800, AppColors.ink)),
                      subtitle: Text(
                          'Booth ${b.boothNumber} · Hall ${b.hall} · ${b.wing} Wing\n${b.mac}',
                          style: ts(12.5, FontWeight.w500, AppColors.muted)),
                      isThreeLine: true,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BoothFormScreen(booth: b))),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.red),
                        onPressed: () => _delete(b),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── ADD / EDIT BOOTH ─────────────────────────

class BoothFormScreen extends StatefulWidget {
  final Booth? booth;
  const BoothFormScreen({super.key, this.booth});
  @override
  State<BoothFormScreen> createState() => _BoothFormScreenState();
}

class _BoothFormScreenState extends State<BoothFormScreen> {
  late final TextEditingController _mac, _company, _number, _hall, _desc, _web, _email, _phone, _products;
  late String _wing;
  late int _color;
  late String _icon;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.booth != null;

  @override
  void initState() {
    super.initState();
    final b = widget.booth;
    _mac = TextEditingController(text: b?.mac ?? '');
    _company = TextEditingController(text: b?.companyName ?? '');
    _number = TextEditingController(text: b?.boothNumber ?? '');
    _hall = TextEditingController(text: b?.hall ?? '');
    _desc = TextEditingController(text: b?.description ?? '');
    _web = TextEditingController(text: b?.website ?? '');
    _email = TextEditingController(text: b?.email ?? '');
    _phone = TextEditingController(text: b?.phone ?? '');
    _products = TextEditingController(text: (b?.products ?? []).join(', '));
    _wing = b?.wing ?? 'Left';
    if (_wing.toLowerCase().startsWith('r')) {
      _wing = 'Right';
    } else {
      _wing = 'Left';
    }
    _color = b?.colorValue ?? boothColors.first;
    _icon = (b != null && boothIcons.containsKey(b.iconKey)) ? b.iconKey : 'business';
  }

  @override
  void dispose() {
    for (final c in [_mac, _company, _number, _hall, _desc, _web, _email, _phone, _products]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _scan() async {
    final code = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const QrScanScreen()));
    if (code != null) {
      final mac = normalizeMac(code);
      setState(() {
        if (mac.isEmpty) {
          _error = 'That QR code is not a valid beacon ID.';
        } else {
          _mac.text = mac;
          _error = null;
        }
      });
    }
  }

  Future<void> _save() async {
    final mac = normalizeMac(_mac.text);
    if (mac.isEmpty) {
      setState(() => _error = 'Enter a valid beacon ID (12 hex characters).');
      return;
    }
    if (_company.text.trim().isEmpty || _number.text.trim().isEmpty) {
      setState(() => _error = 'Company name and booth number are required.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final booth = Booth(
        mac: mac,
        companyName: _company.text.trim(),
        boothNumber: _number.text.trim(),
        hall: _hall.text.trim(),
        description: _desc.text.trim(),
        wing: _wing,
        colorValue: _color,
        iconKey: _icon,
        website: _web.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        products: _products.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      );
      await _db.collection('booths').doc(mac).set(booth.toMap());
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = 'Save failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(TextEditingController c, String label,
      {IconData? icon, int lines = 1, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: lines,
        keyboardType: type,
        decoration: deco(label, icon: icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit Booth' : 'Add Booth')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(
            child: TextField(
              controller: _mac,
              enabled: !_editing, // the MAC is the document ID, so it can't change
              textCapitalization: TextCapitalization.characters,
              decoration: deco('Beacon ID (MAC)', icon: Icons.bluetooth, hint: 'E6:CA:37:81:DD:C1'),
            ),
          ),
          if (!_editing) ...[
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: AppColors.navy),
              onPressed: _scan,
              icon: const Icon(Icons.qr_code_scanner),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        _field(_company, 'Company name', icon: Icons.business),
        Row(children: [
          Expanded(child: _field(_number, 'Booth number')),
          const SizedBox(width: 10),
          Expanded(child: _field(_hall, 'Hall number')),
        ]),
        _field(_desc, 'Description', lines: 3),
        _field(_web, 'Website', icon: Icons.language, type: TextInputType.url),
        _field(_email, 'Email', icon: Icons.mail_outline, type: TextInputType.emailAddress),
        _field(_phone, 'Phone', icon: Icons.call_outlined, type: TextInputType.phone),
        _field(_products, 'Products / services (comma separated)', icon: Icons.inventory_2_outlined),
        Text('Wing', style: ts(14, FontWeight.w800, AppColors.ink)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Left', label: Text('Left Wing')),
            ButtonSegment(value: 'Right', label: Text('Right Wing')),
          ],
          selected: {_wing},
          onSelectionChanged: (s) => setState(() => _wing = s.first),
        ),
        const SizedBox(height: 18),
        Text('Colour', style: ts(14, FontWeight.w800, AppColors.ink)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final c in boothColors)
            GestureDetector(
              onTap: () => setState(() => _color = c),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Color(c),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: _color == c ? AppColors.amber : Colors.transparent, width: 3),
                ),
                child: _color == c
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            ),
        ]),
        const SizedBox(height: 18),
        Text('Icon', style: ts(14, FontWeight.w800, AppColors.ink)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final e in boothIcons.entries)
            GestureDetector(
              onTap: () => setState(() => _icon = e.key),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _icon == e.key ? Color(_color) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _icon == e.key ? AppColors.amber : AppColors.line, width: 2),
                ),
                child: Icon(e.value,
                    color: _icon == e.key ? Colors.white : AppColors.muted),
              ),
            ),
        ]),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!, style: ts(13.5, FontWeight.w700, AppColors.red)),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: _busy ? null : _save,
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: _busy
                ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text('Save', style: ts(16.5, FontWeight.w800, Colors.white)),
          ),
        ),
        const SizedBox(height: 30),
      ]),
    );
  }
}

// ───────────────────────── QR SCANNER ─────────────────────────

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});
  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan beacon QR code')),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) {
          if (_done) return;
          for (final b in capture.barcodes) {
            final v = b.rawValue;
            if (v != null && v.isNotEmpty) {
              _done = true;
              Navigator.pop(context, v);
              break;
            }
          }
        },
      ),
    );
  }
}

// ───────────────────────── PROXIMITY SETTINGS ─────────────────────────

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _enter = -68;
  double _exit = -76;
  bool _loading = true;
  bool _busy = false;
  String? _msg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await _db.collection('settings').doc('proximity').get();
      final m = d.data();
      if (m != null) {
        _enter = (m['enterRssi'] as num?)?.toDouble() ?? _enter;
        _exit = (m['exitRssi'] as num?)?.toDouble() ?? _exit;
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (_exit >= _enter) {
      setState(() => _msg = 'Exit RSSI must be lower (weaker) than Enter RSSI.');
      return;
    }
    setState(() {
      _busy = true;
      _msg = null;
    });
    try {
      await _db.collection('settings').doc('proximity').set({
        'enterRssi': _enter.round(),
        'exitRssi': _exit.round(),
      });
      if (mounted) setState(() => _msg = 'Saved. Visitor apps update instantly.');
    } catch (e) {
      if (mounted) setState(() => _msg = 'Save failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _slider(String title, String help, double value, ValueChanged<double> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: ts(16, FontWeight.w800, AppColors.ink)),
          Text('${value.round()} dBm', style: ts(18, FontWeight.w900, AppColors.navy)),
        ]),
        const SizedBox(height: 4),
        Text(help, style: ts(13, FontWeight.w500, AppColors.muted)),
        Slider(
          min: -100,
          max: -30,
          divisions: 70,
          value: value,
          label: '${value.round()}',
          onChanged: onChanged,
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('-100 (far)', style: ts(11.5, FontWeight.w600, AppColors.muted)),
          Text('-30 (very close)', style: ts(11.5, FontWeight.w600, AppColors.muted)),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proximity Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
        _slider('Enter RSSI', 'How close a visitor must be to open the booth popup.',
            _enter, (v) => setState(() => _enter = v)),
        _slider('Exit RSSI', 'When the visitor is treated as having walked away.',
            _exit, (v) => setState(() => _exit = v)),
        if (_msg != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_msg!, style: ts(13.5, FontWeight.w700, AppColors.blue)),
          ),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: _busy ? null : _save,
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: Text('Save Settings', style: ts(16.5, FontWeight.w800, Colors.white)),
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── VISITORS ─────────────────────────

class VisitorsScreen extends StatelessWidget {
  const VisitorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registered Visitors')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _db.collection('visitors').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return Center(
                child: Text('No visitors registered yet.',
                    style: ts(15, FontWeight.w600, AppColors.muted)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final m = docs[i].data();
              final name = (m['name'] ?? '').toString();
              final phone = (m['phone'] ?? '').toString();
              return Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.line)),
                child: ListTile(
                  leading: CircleAvatar(
                      backgroundColor: AppColors.navy,
                      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white))),
                  title: Text(name, style: ts(15.5, FontWeight.w800, AppColors.ink)),
                  subtitle: Text(phone, style: ts(13.5, FontWeight.w500, AppColors.muted)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}