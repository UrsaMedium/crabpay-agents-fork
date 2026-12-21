import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:crabpay/core/local_storage/local_storage.dart';
import 'package:equatable/equatable.dart';

class GlobalLanguageState extends Equatable {
  final bool isEn;
  const GlobalLanguageState({this.isEn = false});

  GlobalLanguageState copyWith({bool? isEn}) => GlobalLanguageState(isEn: isEn ?? this.isEn);

  @override
  List<Object?> get props => [isEn];
}

class GlobalLanguageCubit extends Cubit<GlobalLanguageState> {
  GlobalLanguageCubit() : super(GlobalLanguageState(isEn: AppLocalStorage.getIsEnLang()));

  void setEnLang({required bool isEn}) {
    unawaited(AppLocalStorage.saveIsEnLang(isEn));
    emit(state.copyWith(isEn: isEn));
  }
}
