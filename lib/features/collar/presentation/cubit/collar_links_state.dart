part of 'collar_links_cubit.dart';

class CollarLinksState extends Equatable {
  const CollarLinksState({this.links = const []});

  final List<CollarLink> links;

  @override
  List<Object?> get props => [links];
}
