import 'dart:async';
import 'dart:developer' as developer;

import 'package:bloc/bloc.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_event.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_state.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_inner_database_handler.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_inner_interface.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';

// TODO(admin): restore these uuid imports when admin product/field id generation is re-enabled.
// import 'package:uuid/uuid.dart';
// import 'package:uuid/v4.dart';

class DatabaseBlocAdmin extends Bloc<DatabaseEventAdmin, DatabaseStateAdmin> {
  // TODO(admin): re-wire this (currently commented) when admin auth-stream handling is restored.
  // final AuthInnerInterface _authInterface;
  // TODO(admin): _authSubscription is never initialized; wire it to an auth stream or remove it.
  late final StreamSubscription<AppAuthUser> _authSubscription;
  DatabaseBlocAdmin({
    required AdminInnerDatabaseHandler databaseHandlerAdmin,
    required AuthInnerInterface authInnerface,
  }) : // TODO(admin): restore this assignment together with the _authInterface field.
       // _authInterface = authInnerface,
       super(const DatabaseStateAdmin()) {
    //
    // TODO(admin): restore uuid generation when the disabled admin handlers are re-enabled.
    // final _uuid = Uuid();

    // Products------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    // add Product
    on<DatabaseEventAddProductAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventAddProduct fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.addProductAdmin(product: event.product);
        emit(state.copyWith(states: DatabaseStatesAdmin.productsAdded));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.productsNotAdded));
        rethrow;
      }
    });

    // delete Product
    on<DatabaseEventDeleteProductAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventDeleteProduct fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.deleteProductAdmin(product: event.product);
        emit(state.copyWith(states: DatabaseStatesAdmin.productsDeleted));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.productsNotDeleted));
        rethrow;
      }
    });

    // update a product
    on<DatabaseEventUpdateProductAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventUpdateProduct fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.updateProductAdmin(product: event.product);
        emit(state.copyWith(states: DatabaseStatesAdmin.productsUpdated));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.productsNotUpdated));
        rethrow;
      }
    });

    // Fields------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    // add Product Field
    on<DatabaseEventAddProductFieldAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventAddProductField fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.addProductFieldAdmin(
          field: event.productField,
        );
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsAdded));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsNotAdded));
        rethrow;
      }
    });

    // delete Product Field
    on<DatabaseEventDeleteProductFieldAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventDeleteProductField fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.deleteProductFieldAdmin(
          field: event.productField,
        );
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsDeleted));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsNotDeleted));
        rethrow;
      }
    });

    on<DatabaseEventUpdateProductFieldAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventUpdateProductField fired');
      developer.log('---');
      emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
      try {
        await databaseHandlerAdmin.updateProductFieldAdmin(field: event.field);
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsUpdated));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsNotUpdated));
        rethrow;
      }
    });

    on<DatabaseEventUpdateProductFieldSwapImageFieldAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventUpdateProductFieldSwapImageField fired');
      developer.log('---');
      emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
      try {
        if (event.oldImageField != null) {
          final oldChangedField = ProductField(
            id: event.oldImageField!.id,
            productId: event.oldImageField!.productId,
            orderToDisplay: event.oldImageField!.orderToDisplay,
            fieldName: event.oldImageField!.fieldName,
            fieldNameRu: event.oldImageField!.fieldNameRu,
            handler: event.oldImageField!.handler,
            fieldDescriptionRu: event.oldImageField!.fieldDescriptionRu,
            fieldDescriptionEng: event.oldImageField!.fieldDescriptionEng,
            fieldInputList: event.oldImageField!.fieldInputList,
            isPriceImage: false,
            priceImages: null,
          );
          await databaseHandlerAdmin.updateProductFieldAdmin(
            field: oldChangedField,
          );
        }
        final newChangedField = ProductField(
          id: event.newImageField.id,
          productId: event.newImageField.productId,
          orderToDisplay: event.newImageField.orderToDisplay,
          fieldName: event.newImageField.fieldName,
          fieldNameRu: event.newImageField.fieldNameRu,
          handler: event.newImageField.handler,
          fieldDescriptionRu: event.newImageField.fieldDescriptionRu,
          fieldDescriptionEng: event.newImageField.fieldDescriptionEng,
          fieldInputList: event.newImageField.fieldInputList,
          isPriceImage: true,
          priceImages: null,
        );
        await databaseHandlerAdmin.updateProductFieldAdmin(
          field: newChangedField,
        );
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsUpdated));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.fieldsNotUpdated));
        rethrow;
      }
    });

    // Currencies------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    // add Currencies
    on<DatabaseEventAddCurrenciesAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventAddCurrencies fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.addCurrenciesAdmin(
          currencies: event.currencies,
        );
        emit(state.copyWith(states: DatabaseStatesAdmin.currenciesAdded));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.currenciesNotAdded));
        rethrow;
      }
    });
    // delet Currencies
    on<DatabaseEventDeleteCurrenciesAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventDeleteCurrencies fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.deleteCurrenciesAdmin(
          currencies: event.currencies,
        );
        emit(state.copyWith(states: DatabaseStatesAdmin.currenciesDeleted));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStatesAdmin.currenciesNotDeleted));
        rethrow;
      }
    });

    //Featured Products ---------------------------------------------------------------------------------------------------------------
    //fetch all featured products

    //add featured product
    on<DatabaseEventAddFeaturedProductAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventAddFeaturedProduct fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.addFeaturedProductAdmin(
          productId: event.product.id,
        );
        emit(state.copyWith(states: DatabaseStatesAdmin.featuedProductsAdded));
      } catch (e) {
        emit(
          state.copyWith(states: DatabaseStatesAdmin.featuedProductsNotAdded),
        );
        rethrow;
      }
    });

    on<DatabaseEventDeleteFeaturedProductAdmin>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventDeleteFeaturedProduct fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStatesAdmin.dbLoading));
        await databaseHandlerAdmin.deleteFeaturedProductAdmin(
          productId: event.product.id,
        );
        emit(
          state.copyWith(states: DatabaseStatesAdmin.featuedProductsDeleted),
        );
      } catch (e) {
        emit(
          state.copyWith(states: DatabaseStatesAdmin.featuedProductsNotDeleted),
        );
        rethrow;
      }
    });
  }

  @override
  Future<void> close() {
    _authSubscription.cancel();
    return super.close();
  }
}
