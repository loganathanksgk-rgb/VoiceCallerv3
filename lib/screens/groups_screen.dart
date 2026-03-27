// lib/screens/groups_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:google_fonts/google_fonts.dart';
import '../db/database_helper.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

// ════════════════════════════════════════════════════════════════
// GROUPS LIST SCREEN
// ════════════════════════════════════════════════════════════════
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});
  @override State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _db = DatabaseHelper.instance;
  List<ContactGroup> _groups = [];
  Map<int, int> _contactCounts = {};

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final groups = await _db.getGroups();
    final counts = <int, int>{};
    for (final g in groups) counts[g.id!] = await _db.getContactCount(g.id!);
    if (mounted) setState(() { _groups = groups; _contactCounts = counts; });
  }

  Future<void> _delete(ContactGroup g) async {
    final ok = await showConfirmDialog(context,
        title: 'Delete Group', message: 'Delete "${g.name}" and all its contacts?');
    if (!ok) return;
    await _db.deleteGroup(g.id!);
    _load();
    if (mounted) context.showSnack('"${g.name}" deleted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      body: Column(children: [
        VCHeader(
          title: 'Contact Groups',
          subtitle: '${_groups.length} group${_groups.length == 1 ? '' : 's'}',
          actions: [
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh, color: Colors.white70),
            ),
          ],
        ),
        Expanded(
          child: _groups.isEmpty
              ? EmptyState(
                  icon: Icons.group_outlined,
                  title: 'No groups yet',
                  message: 'Create a group to start scheduling calls to your friends',
                  buttonLabel: 'Create First Group',
                  onAction: () => _openCreate(),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppTheme.primary,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 100),
                    itemCount: _groups.length,
                    itemBuilder: (_, i) => _GroupCard(
                      group: _groups[i],
                      contactCount: _contactCounts[_groups[i].id] ?? 0,
                      onEdit: () => _openCreate(group: _groups[i]),
                      onDelete: () => _delete(_groups[i]),
                      onTap: () => _openCreate(group: _groups[i]),
                    ),
                  ),
                ),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: Text('New Group', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _openCreate({ContactGroup? group}) async {
    await Navigator.push(context, MaterialPageRoute(
        builder: (_) => CreateGroupScreen(group: group)));
    _load();
  }
}

class _GroupCard extends StatelessWidget {
  final ContactGroup group;
  final int contactCount;
  final VoidCallback onEdit, onDelete, onTap;
  const _GroupCard({required this.group, required this.contactCount,
      required this.onEdit, required this.onDelete, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.groupColors[group.colorIndex % AppTheme.groupColors.length];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.25)),
                ),
                child: Icon(Icons.group, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(group.name, style: GoogleFonts.nunito(
                      fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.person_outline, size: 14, color: AppTheme.textHint),
                    const SizedBox(width: 4),
                    Text('$contactCount contact${contactCount == 1 ? '' : 's'}',
                        style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary)),
                  ]),
                ],
              )),
              PopupMenuButton<String>(
                onSelected: (v) { if (v == 'edit') onEdit(); else onDelete(); },
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit',
                      child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 10), Text('Edit')])),
                  const PopupMenuItem(value: 'delete',
                      child: Row(children: [Icon(Icons.delete_outline, size: 18, color: Colors.red), SizedBox(width: 10), Text('Delete', style: TextStyle(color: Colors.red))])),
                ],
                child: Container(
                  padding: const EdgeInsets.all(6),
                  child: const Icon(Icons.more_vert, color: AppTheme.textHint, size: 20),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// CREATE / EDIT GROUP SCREEN
// ════════════════════════════════════════════════════════════════
class CreateGroupScreen extends StatefulWidget {
  final ContactGroup? group;
  const CreateGroupScreen({super.key, this.group});
  @override State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _db = DatabaseHelper.instance;
  final _nameCtrl = TextEditingController();
  int _selectedColor = 0;
  List<GroupContact> _contacts = [];
  bool _saving = false;

  bool get isEditing => widget.group != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameCtrl.text = widget.group!.name;
      _selectedColor = widget.group!.colorIndex;
      _loadContacts();
    }
  }

  Future<void> _loadContacts() async {
    final contacts = await _db.getGroupContacts(widget.group!.id!);
    if (mounted) setState(() => _contacts = contacts);
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _pickContacts() async {
    final granted = await FlutterContacts.requestPermission();
    if (!granted) { if (mounted) context.showSnack('Contacts permission denied', isError: true); return; }

    final contacts = await FlutterContacts.getContacts(withProperties: true);

    if (!mounted) return;
    final selected = await showModalBottomSheet<List<GroupContact>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContactPickerSheet(
        allContacts: contacts,
        alreadySelected: _contacts,
      ),
    );
    if (selected != null) setState(() => _contacts = selected);
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      context.showSnack('Please enter a group name', isError: true); return;
    }
    if (_contacts.isEmpty) {
      context.showSnack('Please add at least one contact', isError: true); return;
    }
    setState(() => _saving = true);
    try {
      if (isEditing) {
        final updated = widget.group!.copyWith(
            name: _nameCtrl.text.trim(), colorIndex: _selectedColor);
        await _db.updateGroup(updated);
        await _db.replaceGroupContacts(updated.id!, _contacts);
      } else {
        final group = ContactGroup(name: _nameCtrl.text.trim(), colorIndex: _selectedColor);
        final id = await _db.insertGroup(group);
        await _db.replaceGroupContacts(id, _contacts);
      }
      if (mounted) { Navigator.pop(context); context.showSnack(isEditing ? 'Group updated' : 'Group created'); }
    } catch (e) {
      if (mounted) context.showSnack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.groupColors[_selectedColor % AppTheme.groupColors.length];
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Group' : 'Create Group'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text('Save', style: GoogleFonts.nunito(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Name ──
          _card(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Group Name', style: GoogleFonts.nunito(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameCtrl,
                style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  hintText: 'e.g. Friends, Family, Office Team…',
                  prefixIcon: Icon(Icons.group_outlined),
                ),
              ),
            ],
          )),
          const SizedBox(height: 12),
          // ── Color picker ──
          _card(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Group Color', style: GoogleFonts.nunito(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10, runSpacing: 10,
                children: List.generate(AppTheme.groupColors.length, (i) {
                  final c = AppTheme.groupColors[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == i ? Colors.white : Colors.transparent, width: 2),
                        boxShadow: _selectedColor == i
                            ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 8, spreadRadius: 1)]
                            : [],
                      ),
                      child: _selectedColor == i
                          ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                    ),
                  );
                }),
              ),
            ],
          )),
          const SizedBox(height: 12),
          // ── Contacts ──
          _card(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('Contacts (${_contacts.length})', style: GoogleFonts.nunito(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _pickContacts,
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: const Text('Pick Contacts'),
                ),
              ]),
              if (_contacts.isNotEmpty) ...[
                const Divider(height: 16),
                ..._contacts.map((c) => _ContactRow(
                  contact: c,
                  color: color,
                  onRemove: () => setState(() => _contacts.remove(c)),
                )),
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text('No contacts added yet',
                        style: GoogleFonts.nunito(fontSize: 14, color: AppTheme.textHint)),
                  ),
                ),
            ],
          )),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: Icon(isEditing ? Icons.save_outlined : Icons.check),
            label: Text(isEditing ? 'Update Group' : 'Create Group'),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.divider),
    ),
    child: child,
  );
}

class _ContactRow extends StatelessWidget {
  final GroupContact contact;
  final Color color;
  final VoidCallback onRemove;
  const _ContactRow({required this.contact, required this.color, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        ContactAvatar(name: contact.contactName, color: color, size: 38),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(contact.contactName, style: GoogleFonts.nunito(
                fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            Text(contact.phoneNumber, style: GoogleFonts.nunito(
                fontSize: 12, color: AppTheme.textSecondary)),
          ],
        )),
        IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 18, color: AppTheme.textHint),
          padding: EdgeInsets.zero, constraints: const BoxConstraints(),
        ),
      ]),
    );
  }
}

// ── Contact Picker Bottom Sheet ────────────────────────────────────
class _ContactPickerSheet extends StatefulWidget {
  final List<Contact> allContacts;
  final List<GroupContact> alreadySelected;
  const _ContactPickerSheet({required this.allContacts, required this.alreadySelected});
  @override State<_ContactPickerSheet> createState() => _ContactPickerSheetState();
}

class _ContactPickerSheetState extends State<_ContactPickerSheet> {
  late List<GroupContact> _selected;
  List<Contact> _filtered = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.alreadySelected);
    _filtered = widget.allContacts;
  }

  void _search(String q) {
    setState(() {
      _query = q;
      _filtered = q.isEmpty
          ? widget.allContacts
          : widget.allContacts.where((c) =>
              c.displayName.toLowerCase().contains(q.toLowerCase()) ||
              (c.phones.isNotEmpty && c.phones.first.number.contains(q))).toList();
    });
  }

  void _toggle(Contact contact) {
    if (contact.phones.isEmpty) {
      context.showSnack('No phone number for this contact', isError: true); return;
    }
    final number = contact.phones.first.number.replaceAll(RegExp(r'\s|-'), '');
    final existing = _selected.indexWhere((s) => s.phoneNumber == number);
    setState(() {
      if (existing >= 0) _selected.removeAt(existing);
      else _selected.add(GroupContact(groupId: 0, contactName: contact.displayName, phoneNumber: number));
    });
  }

  bool _isSelected(Contact c) {
    if (c.phones.isEmpty) return false;
    final n = c.phones.first.number.replaceAll(RegExp(r'\s|-'), '');
    return _selected.any((s) => s.phoneNumber == n);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(children: [
        // Handle
        Container(margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Text('Select Contacts', style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const Spacer(),
            if (_selected.isNotEmpty) Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.primaryBg, borderRadius: BorderRadius.circular(20)),
              child: Text('${_selected.length} selected',
                  style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primary)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Search
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'Search contacts…',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { _search(''); })
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1),
        Expanded(
          child: _filtered.isEmpty
              ? Center(child: Text('No contacts found',
                  style: GoogleFonts.nunito(color: AppTheme.textHint)))
              : ListView.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) {
                    final c = _filtered[i];
                    final sel = _isSelected(c);
                    final phone = c.phones.isNotEmpty ? c.phones.first.number : 'No number';
                    return ListTile(
                      leading: ContactAvatar(name: c.displayName, color: AppTheme.primary),
                      title: Text(c.displayName, style: GoogleFonts.nunito(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                      subtitle: Text(phone, style: GoogleFonts.nunito(
                          fontSize: 13, color: AppTheme.textSecondary)),
                      trailing: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 26, height: 26,
                        decoration: BoxDecoration(
                          color: sel ? AppTheme.primary : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(color: sel ? AppTheme.primary : AppTheme.border, width: 2),
                        ),
                        child: sel ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                      ),
                      onTap: () => _toggle(c),
                    );
                  },
                ),
        ),
        // Confirm button
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).padding.bottom + 16),
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context, _selected),
            child: Text('Add ${_selected.length} Contact${_selected.length == 1 ? '' : 's'}'),
          ),
        ),
      ]),
    );
  }
}
