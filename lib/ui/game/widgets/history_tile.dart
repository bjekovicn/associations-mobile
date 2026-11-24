import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/widgets/inputs/common_chip.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/game/widgets/report_association_dialog.dart';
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
            ? context.colors.errorOverlay
            : context.colors.successOverlay,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 3,
          color: !isCorrect ? context.colors.error : context.colors.success,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            association.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleMedium,
          ),
          if (association.description != null &&
              context
                  .select((SettingsCubit cubit) => cubit.state.showDescription))
            Text(
              association.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyLarge,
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
                    color: context.colors.error,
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
