import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_text_theme.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/photos/lost_capture.dart';
import 'package:buildflow/core/photos/photo_draft.dart';
import 'package:buildflow/core/photos/photo_picking.dart';
import 'package:buildflow/core/photos/photo_providers.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/photo_draft_tile.dart';
import 'package:buildflow/core/widgets/retry_delete_sheet.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Photos per step, as on the server.
const maxSupplyPhotos = 5;

/// Photos of a receipt or a delivery: picked here, kept under [scope] in
/// `photoDraftsProvider`, sent by the form around it.
class SupplyPhotosField extends ConsumerStatefulWidget {
  const SupplyPhotosField({
    required this.scope,
    required this.requestId,
    required this.title,
    super.key,
  });

  final String scope;
  final String requestId;
  final String title;

  @override
  ConsumerState<SupplyPhotosField> createState() => _SupplyPhotosFieldState();
}

class _SupplyPhotosFieldState extends ConsumerState<SupplyPhotosField> {
  PhotoDraftsNotifier get _photos =>
      ref.read(photoDraftsProvider(widget.scope).notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual<LostCapture?>(
      lostCaptureProvider,
      (_, capture) {
        if (capture == null) return;
        // Providers don't change while the tree builds.
        WidgetsBinding.instance.addPostFrameCallback((_) => _takeLost());
      },
      fireImmediately: true,
    );
  }

  /// A shot of this request that came back after Android killed the app.
  void _takeLost() {
    if (!mounted) return;
    final me = ref.read(currentUserProvider)?.id;
    final taken = ref.read(lostCaptureProvider.notifier).take(
          (t) =>
              t.kind == CaptureKind.supply &&
              t.userId == me &&
              t.id == widget.requestId,
        );
    if (taken != null) _photos.add(taken.paths);
  }

  Future<void> _pick(ImageSource source) async {
    final me = ref.read(currentUserProvider)?.id;
    if (me == null) return;
    final picked = ref.read(photoDraftsProvider(widget.scope)).length;
    final paths = await pickPhotos(
      context,
      ref,
      source: source,
      limit: maxSupplyPhotos - picked,
      target: CaptureTarget.supply(userId: me, requestId: widget.requestId),
    );
    if (mounted) _photos.add(paths);
  }

  Future<void> _onFailed(PhotoDraft draft) async {
    final retry = await showRetryDeleteSheet(
      context,
      title: AppLocalizations.of(context).photoProcessingFailed,
    );
    if (!mounted || retry == null) return;
    retry ? _photos.retry(draft.id) : _photos.remove(draft.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final photos = ref.watch(photoDraftsProvider(widget.scope));
    final canAdd = photos.length < maxSupplyPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(widget.title, style: theme.textTheme.titleMedium),
            ),
            Text(
              l10n.photoCounter(photos.length, maxSupplyPhotos),
              style: theme.textTheme.labelMedium?.copyWith(
                color: context.bfTheme.textSecondary,
                fontFeatures: AppTextTheme.tabular,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacing12),
        if (photos.isNotEmpty) ...[
          Wrap(
            spacing: AppTheme.spacing8,
            runSpacing: AppTheme.spacing8,
            children: [
              for (final draft in photos)
                PhotoDraftTile(
                  key: ValueKey(draft.id),
                  draft: draft,
                  size: 96,
                  onRemove: () => _photos.remove(draft.id),
                  onFailedTap: () => _onFailed(draft),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing12),
        ],
        Row(
          children: [
            Expanded(
              child: BfButton(
                label: l10n.takePhoto,
                icon: Icons.photo_camera_rounded,
                variant: BfButtonVariant.secondary,
                onPressed: canAdd ? () => _pick(ImageSource.camera) : null,
              ),
            ),
            const SizedBox(width: AppTheme.spacing12),
            Expanded(
              child: BfButton(
                label: l10n.fromGallery,
                icon: Icons.photo_library_rounded,
                variant: BfButtonVariant.outline,
                onPressed: canAdd ? () => _pick(ImageSource.gallery) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
