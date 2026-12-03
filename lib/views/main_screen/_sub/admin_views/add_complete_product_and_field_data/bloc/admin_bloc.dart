import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_bloc.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_event.dart';
// TODO(admin): restore ProductField import when AdminEventPushesData is re-implemented against the refactored model.
// import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
// TODO(admin): restore Product import when AdminEventPushesData is re-implemented against the refactored model.
// import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/bloc/admin_event.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/bloc/admin_state.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/s3_price_space_filling/data_and_widgets_preperation.dart';
// TODO(admin): restore AppRoutes import when AdminEventPushesData navigates home again.
// import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

// TODO(admin): restore go_router import when AdminEventPushesData navigates home again.
// import 'package:go_router/go_router.dart';
// TODO(admin): restore uuid import when AdminEventPushesData generates product ids again.
// import 'package:uuid/uuid.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  AdminBloc() : super(const AdminState()) {
    on<AdminEventAdminEnters>((event, emit) {});

    on<AdminEventSubmitsProduct>((event, emit) {
      emit(
        state.copyWith(
          appProduct: event.appProduct,
          states: AdminStates.adminSubmitedAppProduct,
        ),
      );
    });

    on<AdminEventSubmitsFields>((event, emit) {
      emit(
        state.copyWith(
          appProductFields: event.appProductFields,
          states: AdminStates.adminSubmitedAppProductFields,
        ),
      );
    });

    on<AdminEventEntersPriceImageFilling>((event, emit) {
      DataAndWidgetsPreperation dataAndWidgetsPreperation = DataAndWidgetsPreperation(context: event.context);
      emit(
        state.copyWith(dataAndWidgetsPreperation: dataAndWidgetsPreperation),
      );
    });

    on<AdminEventPriceFillingDataIsPrepared>(
      (event, emit) => emit(state.copyWith(states: AdminStates.dataForSpaceFillingIsReady)),
    );

    on<AdminEventSubmitsPriceImage>((event, emit) {
      for (var field in event.fieldsList) {
        if (field.isPriceImage) {
          field.giveImageToAttributes = event.priceImage;
        }
      }
      emit(
        state.copyWith(
          appProductFields: event.fieldsList,
          states: AdminStates.adminSubmitedPriceImage,
        ),
      );
    });

    on<AdminEventPushProductEmidiatly>((event, emit) {
      try {
        event.context.read<DatabaseBlocAdmin>().add(
          DatabaseEventAddProductAdmin(product: event.appProduct),
        );
      } catch (e) {
        Fluttertoast.showToast(msg: "eeeh");
        rethrow;
      }
    });

    on<AdminEventPushesData>((event, emit) async {
      // TODO(admin): re-implement this push flow against the refactored models:
      // Product now requires imageUrl/adPrice/descriptionRu/descriptionEng/
      // shortDescriptionRu/shortDescriptionEng (and no longer has image/description/currencies);
      // ProductField now requires orderToDisplay/fieldNameRu and no longer has order/expectedData.
      // var uuid = Uuid();
      // String theProductId = uuid.v4();
      // Product productToPush = Product(
      //   id: theProductId,
      //   name: state.appProduct!.name,
      //   image: state.appProduct!.image,
      //   description: state.appProduct!.description,
      //   currencies: state.appProduct!.currencies,
      //   category: '',
      // );
      // try {
      //   event.context.read<DatabaseBlocAdmin>().add(
      //     DatabaseEventAddProductAdmin(product: productToPush),
      //   );
      //
      //   for (var field in state.appProductFields!) {
      //     final fieldToPush = ProductField(
      //       id: '',
      //       productId: theProductId,
      //       order: field.order,
      //       fieldName: field.fieldName,
      //       isPriceImage: field.isPriceImage,
      //       handler: field.handler,
      //       priceImages: field.priceImages,
      //       expectedData: field.expectedData,
      //     );
      //     event.context.read<DatabaseBlocAdmin>().add(
      //       DatabaseEventAddProductFieldAdmin(productField: fieldToPush),
      //     );
      //   }
      //   event.context.go(AppRoutes.home.path);
      // } catch (e) {
      //   Fluttertoast.showToast(msg: 'boo');
      // }
    });
  }
}
