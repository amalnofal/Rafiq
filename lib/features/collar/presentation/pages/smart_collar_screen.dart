import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/main_header.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/collar/domain/entities/collar_link.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_links_cubit.dart';
import 'package:rafiq/features/collar/presentation/widgets/link_collar_dialog.dart';
import 'package:rafiq/features/collar/presentation/widgets/smart_collar_card.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'collar_detail_screen.dart';

class SmartCollarScreen extends StatelessWidget {
  const SmartCollarScreen({super.key});

  void _showLinkDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: Theme.of(dialogContext).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: const LinkCollarDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final links = context.watch<CollarLinksCubit>().state.links;
    final pets = context.watch<PetsCubit>().state.pets;

    // A link whose pet is gone (deleted) is not shown.
    final entries = <(CollarLink, PetModel)>[];
    for (final link in links) {
      for (final pet in pets) {
        if (pet.id == link.petId) {
          entries.add((link, pet));
          break;
        }
      }
    }

    return RafiqScaffold(
      padding: EdgeInsets.zero,
      hasMainBottomNav: true,
      body: Column(
        children: [
          MainHeader(
            title: context.l10n.smartCollar,
            subtitle: context.l10n.connectedCollarsCount(entries.length),
            icon: 'assets/icons/add.svg',
            onIconTap: () => _showLinkDialog(context),
          ),

          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sensors_off_rounded,
                          size: 60.sp,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.7),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          context.l10n.noConnectedCollarsMessage,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final (link, pet) = entries[index];
                      return SmartCollarCard(
                        link: link,
                        pet: pet,
                        onUnlink: () {
                          showDialog<void>(
                            context: context,
                            builder: (dialogContext) => CustomInfoDialog(
                              title: dialogContext.l10n.unlinkCollarConfirmTitle,
                              description:
                                  dialogContext.l10n.unlinkCollarConfirmDesc,
                              confirmBtnText: dialogContext.l10n.unlinkBtn,
                              onConfirm: () {
                                Navigator.pop(dialogContext);
                                context.read<CollarLinksCubit>().unlink(
                                  link.petId,
                                );
                              },
                            ),
                          );
                        },
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CollarDetailScreen(collar: link, pet: pet),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
