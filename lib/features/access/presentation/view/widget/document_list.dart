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

  static String _label(DocumentKind kind) => switch (kind) {
    DocumentKind.idFront => 'وش البطاقة',
    DocumentKind.idBack => 'ضهر البطاقة',
    DocumentKind.selfie => 'صورة شخصية',
    DocumentKind.license => 'الرخصة',
    DocumentKind.vehiclePhoto => 'صورة المركبة',
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text('مستنداتك', style: context.text.heading),
          for (final MapEntry(key: kind, value: chip) in documents.entries)
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: Text(_label(kind), style: context.text.body)),
                chip,
              ],
            ),
        ],
      ),
    );
  }
}
