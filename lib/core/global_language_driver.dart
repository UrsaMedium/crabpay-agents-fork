import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class GlobalLanguageState extends Equatable {
  final bool isEn;
  const GlobalLanguageState({this.isEn = false});

  GlobalLanguageState copyWith({bool? isEn}) => GlobalLanguageState(isEn: isEn ?? this.isEn);

  @override
  List<Object?> get props => [isEn];
}

class GlobalLanguageCubit extends Cubit<GlobalLanguageState> {
  GlobalLanguageCubit() : super(GlobalLanguageState());

  void setEnLang({required bool isEn}) {
    emit(state.copyWith(isEn: isEn));
  }
}
