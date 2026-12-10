import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/settings/presentation/Widgets/account_info_row.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_info_cubit.dart';

class AccountInfoSection extends StatelessWidget {
  const AccountInfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    // The card shows the loaded info, so it never waits on ProfileCubit timing.
    return BlocProvider(
      create: (_) => getIt<AccountInfoCubit>()..load(),
      child: const _AccountInfoCard(),
    );
  }
}

class _AccountInfoCard extends StatelessWidget {
  const _AccountInfoCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final user = state.user;

        if (user == null) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // Prefer the fresh server values once they are loaded.
        final loaded = context.watch<AccountInfoCubit>().state;
        final info = loaded is AccountInfoLoaded ? loaded.info : null;

        // Without a known email the card would jump when the data arrives,
        // so wait for it instead.
        if (info == null && user.email.isEmpty && loaded is AccountInfoLoading) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final firstName = info?.firstName ?? user.firstName;
        final lastName = info?.lastName ?? user.lastName;
        final email = info?.email ?? user.email;
        final phone = info?.phone ?? user.phone ?? "";
        DateTime joinedDate = user.joinedAt ?? DateTime.now();

        return CustomContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.account_information,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: AppDimensions.paddingM),

              AccountInfoRow(
                label: context.l10n.name,
                value: "$firstName $lastName",
              ),
              const Divider(),

              AccountInfoRow(label: context.l10n.email, value: email),
              const Divider(),

              AccountInfoRow(
                label: context.l10n.phone_number,
                value: phone.isEmpty ? "-" : phone,
                direction: TextDirection.ltr,
              ),
              const Divider(),

              AccountInfoRow(
                label: context.l10n.join_date,
                value: DateHelper.formatYearMonth(joinedDate, context),
              ),
            ],
          ),
        );
      },
    );
  }
}
