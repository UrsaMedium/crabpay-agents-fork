import 'dart:async';

import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/home_page/driver/home_page_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/home_page/view/material/material_home_page_view.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/home_page/view/web_material/web_material_home_page_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePageDriver extends StatefulWidget {
  const HomePageDriver({super.key});

  @override
  State<HomePageDriver> createState() => _HomePageDriverState();
}

class _HomePageDriverState extends State<HomePageDriver> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final HomePageCubit _homePageCubit;
  Completer<void>? _refreshCompleter;

  @override
  void initState() {
    super.initState();
    _homePageCubit = HomePageCubit(
      dbBloc: context.read<DatabaseBloc>(),
      layoutCubit: context.read<AppLayoutCubit>(),
    );
  }

  @override
  void dispose() {
    _homePageCubit.close();
    super.dispose();
  }

  Future<void> _reFresher(BuildContext context) async {
    _refreshCompleter = Completer();
    context.read<DatabaseBloc>().add(
      DatabaseEventInitialize(
        currentUser: context.read<AuthBloc>().state.currentUser,
      ),
    );
    await _refreshCompleter!.future;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider.value(
      value: _homePageCubit,
      child: BlocListener<DatabaseBloc, DatabaseState>(
        listenWhen: (previous, current) =>
            previous.states == DatabaseStates.dbLoading && current.states != DatabaseStates.dbLoading,
        listener: (context, dbState) {
          if (!(_refreshCompleter?.isCompleted ?? true)) {
            _refreshCompleter!.complete();
          }
        },
        child: Builder(
          builder: (context) {
            context.select<HomePageCubit, HomePageLayout>(
              (cubit) => cubit.state.layout,
            );
            if (kIsWeb) {
              return WebMaterialHomePageView(reFresher: () => _reFresher(context));
            }
            final materialAndroidView = MaterialHomePageView(reFresher: () => _reFresher(context));

            if (defaultTargetPlatform == TargetPlatform.iOS) {
              // TODO(platform-ui): iOS (Cupertino) UI
              return materialAndroidView;
            }
            // Material Android UI
            return materialAndroidView;
          },
        ),
      ),
    );
  }
}
