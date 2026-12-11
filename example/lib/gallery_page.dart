import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';

/// One scrolling page with a section per widget group.
class GalleryPage extends StatelessWidget {
  const GalleryPage({
    required this.isDark,
    required this.onToggleTheme,
    super.key,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppCommonBar(
        title: 'core_package gallery',
        showBackButton: false,
        actions: [
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: onToggleTheme,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
        children: const [
          _Section('Buttons', _Buttons()),
          _Section('Form fields', _Fields()),
          _Section('Cards, chips, badges', _Cards()),
          _Section('Loading, empty, error', _States()),
          _Section('Dialogs, sheets, snackbars', _Dialogs()),
          _Section('Screens', _Screens()),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

const _gap = SizedBox(height: 12);

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    void tap() => AppSnackbar.show(context, 'Tapped');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(label: 'Primary', icon: Icons.check, onPressed: tap),
        _gap,
        AppButton(
          label: 'Secondary',
          variant: AppButtonVariant.secondary,
          onPressed: tap,
        ),
        _gap,
        AppButton(
          label: 'Outlined',
          variant: AppButtonVariant.outlined,
          onPressed: tap,
        ),
        _gap,
        AppButton(
          label: 'Gradient',
          variant: AppButtonVariant.gradient,
          onPressed: tap,
        ),
        _gap,
        AppButton(
          label: 'With leading widget',
          leading: const CircleAvatar(radius: 10, child: Text('A')),
          onPressed: tap,
        ),
        _gap,
        const AppButton(label: 'Loading', isLoading: true, onPressed: null),
        _gap,
        const AppButton(label: 'Disabled', onPressed: null),
        _gap,
        AppButton(
          label: 'Text button',
          variant: AppButtonVariant.text,
          expand: false,
          onPressed: tap,
        ),
      ],
    );
  }
}

class _Fields extends StatefulWidget {
  const _Fields();

  @override
  State<_Fields> createState() => _FieldsState();
}

class _FieldsState extends State<_Fields> {
  final _formKey = GlobalKey<FormState>();
  String? _source;
  DateTime? _date;
  bool _agree = false;
  String? _priority;
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchField(
            hintText: 'Search leads',
            onChanged: (q) => debugPrint('search: $q'),
          ),
          _gap,
          AppTextField(
            label: 'Email',
            hintText: 'name@company.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.compose([
              Validators.required(),
              Validators.email(),
            ]),
          ),
          _gap,
          AppTextField(
            label: 'Password',
            obscureText: _obscure,
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          _gap,
          const AppTextField(
            label: 'Notes',
            hintText: 'Multi-line with a counter',
            minLines: 3,
            maxLines: 6,
            maxLength: 300,
          ),
          _gap,
          const AppTextField(
            label: 'Read-only',
            initialValue: 'Cannot edit this',
            readOnly: true,
          ),
          _gap,
          AppDropdownField<String>(
            label: 'Source',
            hintText: 'Pick a source',
            value: _source,
            items: const ['Website', 'Referral', 'Cold call'],
            itemLabel: (s) => s,
            onChanged: (v) => setState(() => _source = v),
            validator: (v) => v == null ? 'Required' : null,
          ),
          _gap,
          AppDateField(
            label: 'Follow-up date',
            value: _date,
            onChanged: (d) => setState(() => _date = d),
          ),
          _gap,
          AppCheckbox(
            label: 'I agree',
            value: _agree,
            onChanged: (v) => setState(() => _agree = v),
          ),
          AppRadioGroup<String>(
            options: const ['Low', 'Medium', 'High'],
            optionLabel: (s) => s,
            value: _priority,
            onChanged: (v) => setState(() => _priority = v),
          ),
          _gap,
          AppButton(
            label: 'Validate form',
            onPressed: () => _formKey.currentState?.validate(),
          ),
        ],
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => AppSnackbar.show(context, 'Card tapped'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Acme Corp',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const AppBadge(count: 3),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Tap the card. Chips use the status tones.'),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppChip(label: 'Neutral'),
              AppChip(label: 'Won', tone: AppStatusTone.success),
              AppChip(label: 'Follow-up', tone: AppStatusTone.warning),
              AppChip(label: 'Lost', tone: AppStatusTone.danger),
            ],
          ),
        ],
      ),
    );
  }
}

class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            AppLoadingSpinner.small(),
            AppLoadingSpinner(),
            AppLoadingSpinner.large(),
          ],
        ),
        _gap,
        const AppShimmerListTile(),
        const AppSkeletonBox(height: 80, borderRadius: 20),
        _gap,
        const AppCard(
          child: AppEmptyState(
            icon: Icons.people_alt_outlined,
            title: 'No leads yet',
            message: 'Add your first lead to get started',
          ),
        ),
        _gap,
        AppCard(
          child: AppErrorState(
            message: 'Could not load leads',
            onRetry: () => AppSnackbar.show(context, 'Retry'),
          ),
        ),
      ],
    );
  }
}

class _Dialogs extends StatelessWidget {
  const _Dialogs();

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    final actions = <String, VoidCallback>{
      'Confirm (destructive)': () => AppDialogs.showConfirm(
            context,
            title: 'Delete lead?',
            message: 'This cannot be undone.',
            confirmLabel: 'Delete',
            isDestructive: true,
          ),
      'Alert': () => AppDialogs.showAlert(
            context,
            title: 'Heads up',
            message: 'Something needs your attention.',
          ),
      'Status: success': () => AppDialogs.showStatus(
            context,
            title: 'Ticket submitted',
            message: 'We will reply within 24 hours.',
            buttonLabel: 'Done',
          ),
      'Status: warning': () => AppDialogs.showStatus(
            context,
            tone: AppStatusTone.warning,
            title: 'Session ending soon',
          ),
      'Status: danger': () => AppDialogs.showStatus(
            context,
            tone: AppStatusTone.danger,
            title: 'Payment failed',
            message: 'Please try another card.',
          ),
      'Action sheet': () => AppDialogs.showActionSheet<String>(
            context,
            title: 'Lead actions',
            items: const [
              AppActionSheetItem(
                label: 'WhatsApp',
                value: 'wa',
                icon: Icons.chat_rounded,
                iconColor: Colors.green,
              ),
              AppActionSheetItem(
                label: 'Add activity',
                value: 'activity',
                icon: Icons.add_task_rounded,
              ),
              AppActionSheetItem(
                label: 'Delete',
                value: 'delete',
                icon: Icons.delete_outline_rounded,
                isDestructive: true,
              ),
            ],
          ),
      'Bottom sheet': () => AppDialogs.showAppBottomSheet<void>(
            context,
            title: 'Add note',
            builder: (sheetContext) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppTextField(
                  label: 'Note',
                  autofocus: true,
                  minLines: 3,
                  maxLines: 6,
                ),
                _gap,
                AppButton(
                  label: 'Save',
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
          ),
      'Form dialog': () => AppDialogs.showFormDialog<String>(
            context,
            title: 'Rename',
            builder: (_) => AppTextField(
              label: 'Name',
              controller: controller,
              validator: Validators.required(),
            ),
            onSubmit: () async => controller.text,
          ),
      'Snackbar: success': () => AppSnackbar.showSuccess(context, 'Saved'),
      'Snackbar: warning': () =>
          AppSnackbar.showWarning(context, 'Check your input'),
      'Snackbar: error': () => AppSnackbar.showError(
            context,
            'Could not save',
            action: SnackBarAction(label: 'Retry', onPressed: () {}),
          ),
      'Snackbar: neutral': () => AppSnackbar.show(context, 'Hello'),
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in actions.entries)
          AppButton(
            label: entry.key,
            variant: AppButtonVariant.outlined,
            expand: false,
            onPressed: entry.value,
          ),
      ],
    );
  }
}

class _Screens extends StatelessWidget {
  const _Screens();

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => page),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'Refreshable list',
          icon: Icons.list,
          onPressed: () => open(const _ListDemo()),
        ),
        _gap,
        AppButton(
          label: 'Sliver app bar',
          icon: Icons.view_day_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: () => open(const _SliverDemo()),
        ),
      ],
    );
  }
}

enum _ListMode { items, loading, empty, error }

class _ListDemo extends StatefulWidget {
  const _ListDemo();

  @override
  State<_ListDemo> createState() => _ListDemoState();
}

class _ListDemoState extends State<_ListDemo> {
  _ListMode _mode = _ListMode.items;

  @override
  Widget build(BuildContext context) {
    final items = _mode == _ListMode.items
        ? List.generate(20, (i) => 'Lead ${i + 1}')
        : <String>[];

    return Scaffold(
      appBar: AppCommonBar(
        title: 'Refreshable list',
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final m in _ListMode.values)
                  ChoiceChip(
                    label: Text(m.name),
                    selected: _mode == m,
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: AppRefreshableList<String>(
        items: items,
        isLoading: _mode == _ListMode.loading,
        errorMessage: _mode == _ListMode.error ? 'Network error' : null,
        emptyTitle: 'No leads found',
        emptyMessage: 'Pull down to refresh',
        onRefresh: () => Future.delayed(const Duration(seconds: 1)),
        padding: const EdgeInsets.all(16),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, item, __) => AppCard(child: Text(item)),
      ),
    );
  }
}

class _SliverDemo extends StatelessWidget {
  const _SliverDemo();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          AppSliverBar(
            title: 'Sliver app bar',
            expandedHeight: 160,
            stretch: true,
            overflowMenuItems: [
              AppOverflowMenuItem(
                  label: 'Share', icon: Icons.share, onTap: () {}),
              AppOverflowMenuItem(
                label: 'Delete',
                icon: Icons.delete_outline,
                isDestructive: true,
                onTap: () {},
              ),
            ],
          ),
          SliverList.builder(
            itemCount: 30,
            itemBuilder: (_, i) => ListTile(title: Text('Row ${i + 1}')),
          ),
        ],
      ),
    );
  }
}
