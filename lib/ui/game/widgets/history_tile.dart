import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/core/config/dependencies_config.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/ui/shared/common_chip.dart';
import '/ui/game/state/game_bloc.dart';
import 'report_association_dialog.dart';
import '/core/extensions/extensions.dart';
import '/app/associations/domain/entities/association_entity.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({
    super.key,
    required this.association,
    required this.isCorrect,
  });

  final AssociationEntity association;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(10),
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: !isCorrect
            ? Colors.red.withValues(alpha: 0.6)
            : Colors.green.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 3,
          color: !isCorrect ? Colors.red : Colors.green,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            association.name,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (association.description != null &&
              getIt<SettingsRepository>().showDescription)
            Text(
              association.description!,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w300,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CommonChip(
                  text: association.category.name,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showReportModal(context),
                  child: CommonChip(
                    text: context.l10n.report,
                    color: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showReportModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<GameBloc>(),
        child: ReportAssociationDialog(association: association),
      ),
    );
  }
}
