import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/utils/date_formatter.dart';
import 'package:buildflow/core/utils/number_text.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/bf_chip.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/features/projects/domain/entities/project.dart';
import 'package:buildflow/features/projects/presentation/providers/project_provider.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Items per request, as on the server.
const _maxItems = 50;

class _ItemFields {
  final name = TextEditingController();
  final quantity = TextEditingController();
  String? unit;

  void dispose() {
    name.dispose();
    quantity.dispose();
  }
}

/// A foreman orders materials: the project, what and how much, by when.
/// Pops `true` once the request is sent.
class NewSupplyRequestScreen extends ConsumerStatefulWidget {
  const NewSupplyRequestScreen({this.initialProjectId, super.key});

  final String? initialProjectId;

  @override
  ConsumerState<NewSupplyRequestScreen> createState() =>
      _NewSupplyRequestScreenState();
}

class _NewSupplyRequestScreenState
    extends ConsumerState<NewSupplyRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  final List<_ItemFields> _items = [_ItemFields()];

  /// The same for every attempt to send this form: a request that got
  /// through without an answer isn't created twice.
  final String _clientId = const Uuid().v4();

  late String? _projectId = widget.initialProjectId;
  DateTime? _neededBy;
  bool _submitting = false;

  @override
  void dispose() {
    _note.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _removeItem(_ItemFields item) {
    setState(() => _items.remove(item));
    // The fields let go of their controllers when the frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = await showDatePicker(
      context: context,
      initialDate: _neededBy ?? today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (day != null && mounted) setState(() => _neededBy = day);
  }

  void _say(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit(Project? project) async {
    if (_submitting) return;
    final l10n = AppLocalizations.of(context);
    if (project == null) {
      _say(l10n.selectProjectHint);
      return;
    }
    final valid = _formKey.currentState!.validate();
    if (!valid) return;
    final defaultUnit = _units(l10n).first;

    setState(() => _submitting = true);
    final result = await ref.read(supplyProvider.notifier).create(
          project: project,
          clientId: _clientId,
          items: [
            for (final item in _items)
              (
                name: item.name.text.trim(),
                quantity: NumberText.parse(item.quantity.text)!,
                unit: item.unit ?? defaultUnit,
              ),
          ],
          note: _note.text.trim(),
          neededBy: _neededBy,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    switch (result) {
      case Success(:final data):
        _say(l10n.supplyCreated(data.number));
        Navigator.of(context).pop(true);
      case Err(:final failure):
        // The form keeps everything, so the foreman can send it again.
        _say(l10n.failureMessage(failure));
    }
  }

  static List<String> _units(AppLocalizations l10n) =>
      l10n.supplyUnits.split(',');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final projects = ref.watch(projectsProvider);
    final active = [
      for (final p in projects.valueOrNull ?? const <Project>[])
        if (p.status.isActive) p,
    ];
    // One project needs no choosing.
    final project = active.length == 1
        ? active.single
        : active.where((p) => p.id == _projectId).firstOrNull;

    return Form(
      key: _formKey,
      child: SupplyForm(
        title: l10n.supplyNew,
        submitLabel: l10n.supplySend,
        isSubmitting: _submitting,
        onSubmit: () => _submit(project),
        children: [
          Text(
            l10n.stepProject,
            style: theme.textTheme.labelMedium?.copyWith(
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacing8),
          if (projects.hasError && !projects.hasValue)
            Text(l10n.failureMessage(projects.error!))
          else if (!projects.hasValue)
            const LinearProgressIndicator()
          else if (active.isEmpty)
            Text(
              l10n.noActiveProjects,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: t.textSecondary,
              ),
            )
          else
            Wrap(
              spacing: AppTheme.spacing8,
              children: [
                for (final p in active)
                  // A chip in a Wrap would take the whole line.
                  IntrinsicWidth(
                    child: BfChip(
                      label: p.name,
                      selected: p.id == project?.id,
                      onTap: () => setState(() => _projectId = p.id),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: AppTheme.spacing16),
          Text(l10n.supplyMaterials, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppTheme.spacing8),
          for (final item in _items) ...[
            _ItemCard(
              key: ObjectKey(item),
              item: item,
              units: _units(l10n),
              onUnit: (unit) => setState(() => item.unit = unit),
              onRemove: _items.length > 1 ? () => _removeItem(item) : null,
            ),
            const SizedBox(height: AppTheme.cardGap),
          ],
          if (_items.length < _maxItems)
            BfButton(
              label: l10n.supplyAddItem,
              icon: Icons.add_rounded,
              variant: BfButtonVariant.outline,
              onPressed: () => setState(() => _items.add(_ItemFields())),
            ),
          const SizedBox(height: AppTheme.spacing24),
          BfCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.event_rounded),
              title: Text(l10n.supplyNeededByLabel),
              subtitle: Text(
                _neededBy == null
                    ? l10n.supplyNeededByEmpty
                    : DateFormatter.relative(
                        _neededBy!,
                        today: l10n.today,
                        yesterday: l10n.yesterday,
                      ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: AppTheme.spacing16),
          BfTextField(
            label: l10n.supplyNote,
            hint: l10n.supplyNoteHint,
            controller: _note,
            minLines: 2,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.units,
    required this.onUnit,
    required this.onRemove,
    super.key,
  });

  final _ItemFields item;
  final List<String> units;
  final ValueChanged<String> onUnit;

  /// `null` for the only item left.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = item.unit ?? units.first;
    return BfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BfTextField(
                  label: l10n.supplyItemName,
                  hint: l10n.supplyItemNameHint,
                  controller: item.name,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l10n.required : null,
                ),
              ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing12),
          BfTextField(
            label: l10n.supplyItemQuantity(unit),
            controller: item.quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final quantity = NumberText.parse(v ?? '');
              return quantity == null || quantity < 0.001
                  ? l10n.supplyInvalidNumber
                  : null;
            },
          ),
          const SizedBox(height: AppTheme.spacing4),
          Wrap(
            spacing: AppTheme.spacing8,
            children: [
              for (final u in units)
                IntrinsicWidth(
                  child: BfChip(
                    label: u,
                    selected: u == unit,
                    onTap: () => onUnit(u),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
