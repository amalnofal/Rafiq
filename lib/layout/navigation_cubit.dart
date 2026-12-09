import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the selected bottom-nav tab. Created inside MainLayout, so it
/// starts on the first tab every time the user logs in.
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  void setIndex(int index) => emit(index);
}
