import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum AppTab { available, errands, wallet, account }

/// Holds the open tab.
@injectable
class AppSectionCubit extends Cubit<AppTab> {
  AppSectionCubit() : super(AppTab.available);

  void open(AppTab tab) => emit(tab);
}
