import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:material_ui/material_ui.dart';

/// The driver's documents, each with where it stands.
class DocumentList extends StatelessWidget {
  const DocumentList({super.key, required this.documents});

  final Map<DocumentKind, StatusChip> documents;

  static String _label(AppLocalizations l10n, DocumentKind kind) =>
      switch (kind) {
        DocumentKind.idFront => l10n.documentIdFront,
        DocumentKind.idBack => l10n.documentIdBack,
        DocumentKind.selfie => l10n.documentSelfie,
        DocumentKind.license => l10n.documentLicense,
        DocumentKind.vehiclePhoto => l10n.documentVehiclePhoto,
      };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(context.l10n.yourDocuments, style: context.text.heading),
          for (final MapEntry(key: kind, value: chip) in documents.entries)
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(
                    _label(context.l10n, kind),
                    style: context.text.body,
                  ),
                ),
                chip,
              ],
            ),
        ],
      ),
    );
  }
}
