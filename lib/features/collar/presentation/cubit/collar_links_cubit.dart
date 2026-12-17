import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/collar/data/datasources/collar_links_local_data_source.dart';
import 'package:rafiq/features/collar/domain/entities/collar_link.dart';

part 'collar_links_state.dart';

/// The collars linked to the user's pets. App-wide because the collar tab and
/// `PetsCubit` both read it. The link is local only (no pairing API), and it
/// is cleared on logout. One collar per pet.
class CollarLinksCubit extends Cubit<CollarLinksState> {
  CollarLinksCubit(this._local) : super(CollarLinksState(links: _local.read()));

  final CollarLinksLocalDataSource _local;

  Future<void> link({required String petId, required String collarId}) async {
    final links = [
      for (final link in state.links)
        if (link.petId != petId) link,
      CollarLink(collarId: collarId, petId: petId, linkedAt: DateTime.now()),
    ];
    await _update(links);
  }

  Future<void> unlink(String petId) =>
      _update([
        for (final link in state.links)
          if (link.petId != petId) link,
      ]);

  /// Forgets the links of the user who left. The saved copy is wiped by the
  /// session clean-up.
  void clear() => emit(const CollarLinksState());

  Future<void> _update(List<CollarLink> links) async {
    emit(CollarLinksState(links: links));
    await _local.save(links);
  }
}
