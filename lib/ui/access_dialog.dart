import 'package:flutter/material.dart';

import '../language.dart';
import '../server/access.dart';
import 'theme.dart';

class AccessDialog extends StatefulWidget {
  const AccessDialog({super.key, required this.access});

  final Access access;

  @override
  State<AccessDialog> createState() => _AccessDialogState();
}

class _AccessDialogState extends State<AccessDialog> {
  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  late bool _anonymous = widget.access.anonymous;
  late bool _anonymousReadOnly = widget.access.anonymousReadOnly;
  late final _users = [
    for (final user in widget.access.users) _UserDraft(user),
    if (widget.access.users.isEmpty) _UserDraft(),
  ];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _addUser() {
    setState(() => _users.add(_UserDraft()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _submit() {
    if (!_anonymous) {
      final invalid = _formKey.currentState!.validateGranularly();
      if (invalid.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final field = invalid.first;
          if (field.mounted) Scrollable.ensureVisible(field.context);
        });
        return;
      }
    }
    Navigator.pop(
        context,
        Access(
          anonymous: _anonymous,
          anonymousReadOnly: _anonymousReadOnly,
          users: _anonymous
              ? widget.access.users
              : [for (final user in _users) user.account],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      scrollable: true,
      title: Text(t.access,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
      content: SizedBox(
        width: 490,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.lock_open_rounded),
                    label: Text(t.anonymous)),
                ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.lock_outline_rounded),
                    label: Text(t.account)),
              ],
              selected: {_anonymous},
              onSelectionChanged: (values) =>
                  setState(() => _anonymous = values.single),
              style: SegmentedButton.styleFrom(
                textStyle: titleStyle,
                selectedBackgroundColor: colors.primary,
                selectedForegroundColor: colors.onPrimary,
                side: BorderSide(color: colors.outlineVariant),
              ),
            ),
            const SizedBox(height: 16),
            if (_anonymous)
              SwitchListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                tileColor: colors.surfaceContainerHighest,
                title: Text(t.readOnly, style: titleStyle),
                subtitle: Text(_anonymousReadOnly ? t.readHint : t.writeHint,
                    style: const TextStyle(fontSize: 12)),
                value: _anonymousReadOnly,
                onChanged: (value) =>
                    setState(() => _anonymousReadOnly = value),
              )
            else ...[
              Row(children: [
                Text(t.userCount(_users.length), style: titleStyle),
                const Spacer(),
                TextButton.icon(
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                  label: Text(t.addUser),
                  onPressed: _addUser,
                ),
              ]),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 236),
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Form(
                    key: _formKey,
                    child: Column(children: [
                      for (final user in _users)
                        _UserRow(
                          key: ObjectKey(user),
                          user: user,
                          duplicate: (name) => _users.any((other) =>
                              other != user && other.name.trim() == name),
                          onRemove: _users.length == 1
                              ? null
                              : () => setState(() => _users.remove(user)),
                        ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(t.passwordHint,
                  style:
                      TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: _submit, child: Text(t.save)),
      ],
    );
  }
}

// Rows keep their own drafts so removing an earlier row never moves credentials
// between accounts. The live settings change only when the dialog is saved.
class _UserDraft {
  _UserDraft([Account? user])
      : name = user?.name ?? '',
        password = user?.password ?? '',
        readOnly = user?.readOnly ?? false;

  String name;
  String password;
  bool readOnly;
  bool hidden = true;

  Account get account =>
      Account(name: name.trim(), password: password, readOnly: readOnly);
}

class _UserRow extends StatefulWidget {
  const _UserRow(
      {super.key,
      required this.user,
      required this.duplicate,
      required this.onRemove});
  final _UserDraft user;
  final bool Function(String) duplicate;
  final VoidCallback? onRemove;

  @override
  State<_UserRow> createState() => _UserRowState();
}

class _UserRowState extends State<_UserRow> {
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final user = widget.user;
    final colors = Theme.of(context).colorScheme;
    const fieldStyle = TextStyle(fontSize: 13);
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: TextFormField(
              initialValue: user.name,
              style: fieldStyle,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              decoration: InputDecoration(
                  labelText: t.username,
                  contentPadding: padding,
                  errorMaxLines: 3),
              onChanged: (value) => user.name = value,
              validator: (text) {
                final name = text?.trim() ?? '';
                if (!Account.validName(name)) return t.invalidUser;
                return widget.duplicate(name) ? t.duplicateUser : null;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: TextFormField(
              initialValue: user.password,
              style: fieldStyle,
              obscureText: user.hidden,
              enableSuggestions: false,
              autocorrect: false,
              onChanged: (value) => user.password = value,
              decoration: InputDecoration(
                labelText: t.password,
                contentPadding: padding,
                suffixIconConstraints:
                    const BoxConstraints.tightFor(width: 36, height: 36),
                suffixIcon: IconButton(
                  tooltip: user.hidden ? t.showPassword : t.hidePassword,
                  icon: Icon(
                      user.hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 17),
                  onPressed: () => setState(() => user.hidden = !user.hidden),
                ),
              ),
              validator: (text) =>
                  text == null || text.isEmpty ? t.invalidPassword : null,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 48,
            width: t == Language.english ? 132 : 88,
            child: DropdownButtonHideUnderline(
              child: _PermissionDropdown(
                language: t,
                color: colors.primary,
                value: user.readOnly,
                onChanged: (value) => setState(() => user.readOnly = value!),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox.square(
            dimension: 48,
            child: IconButton(
              tooltip: t.removeUser,
              icon: const Icon(Icons.delete_outline_rounded, size: 22),
              onPressed: widget.onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionDropdown extends DropdownButton<bool> {
  _PermissionDropdown({
    required Language language,
    required Color color,
    required super.value,
    required super.onChanged,
  }) : super(
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          focusColor: Colors.transparent,
          icon: const Icon(Icons.expand_more_rounded, size: 21),
          borderRadius: BorderRadius.circular(12),
          style: titleStyle.copyWith(color: color),
          items: [
            DropdownMenuItem(value: false, child: Text(language.fullAccess)),
            DropdownMenuItem(value: true, child: Text(language.readOnly)),
          ],
        );

  // DropdownButton's constructor enforces a 48 px minimum for itemHeight.
  @override
  double get itemHeight => menuItemHeight;
}
