import 'dart:async';
import 'dart:developer' as developer;
import 'package:bloc/bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_inner_interface.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/inner_database_handler.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/color_generator.dart';

// import 'package:uuid/uuid.dart';
// import 'package:uuid/v4.dart';

class DatabaseBloc extends Bloc<DatabaseEvent, DatabaseState> {
  final AuthInnerInterface _authInterface;
  late final StreamSubscription<AppAuthUser> _authSubscription;
  final Set<String> _attemptedTintColorProductIds = <String>{};
  DatabaseBloc({
    required InnerDatabaseHandler databaseHandler,
    required AuthInnerInterface authInnerface,
  }) : _authInterface = authInnerface,
       super(const DatabaseState()) {
    //
    // final _uuid = Uuid();

    //Initial call------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    on<DatabaseEventInitialize>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventInitialize fired');
      developer.log('---');
      try {
        _attemptedTintColorProductIds.clear();
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        final products = await databaseHandler.fetchAllProducts();
        final featuredProductIds = await databaseHandler.fetchAllFeaturedProducts();
        List<String> userPreferenceProductIds = [];
        if (!event.currentUser.isAnonymous) {
          userPreferenceProductIds = await databaseHandler.fetchUserPreferences(
            userId: event.currentUser.id,
          );
        }

        List<Product> featuredProducts = [];
        for (var productId in featuredProductIds) {
          featuredProducts.add(
            products!.firstWhere((product) => product.id == productId),
          );
        }
        List<Product> userPreferenceProducts = [];
        for (var productId in userPreferenceProductIds) {
          userPreferenceProducts.add(
            products!.firstWhere((product) => product.id == productId),
          );
        }
        emit(
          state.copyWith(
            products: products,
            featuredProducts: featuredProducts,
            userPreferences: userPreferenceProducts,
          ),
        );
        emit(state.copyWith(states: DatabaseStates.initialized));
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.notInitialized));
        rethrow;
      }
    });

    on<DatabaseEventFlushUserData>((event, emit) {
      try {
        emit(
          state.copyWith(
            // productFields: null,
            userPreferences: [],
            // currencies: null,
            // featuredProducts: null,
            // products: null,
            states: DatabaseStates.flushedUserData,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.fail));
        rethrow;
      }
    });

    // Products------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    // fetch all Poducts
    on<DatabaseEventFetchAllProducts>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventFetchAllProductsForAdmin fired');
      developer.log('---');
      try {
        _attemptedTintColorProductIds.clear();
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        final products = await databaseHandler.fetchAllProducts();
        emit(
          state.copyWith(
            products: products,
            states: DatabaseStates.productsFetched,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.productsNotFetched));
        rethrow;
      }
    });

    // Fields------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    // fetch Product Fields
    on<DatabaseEventFetchProductFields>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventFetchProductFields fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        final productFields = await databaseHandler.fetchProductFields(
          productId: event.productId,
        );
        if (productFields == null) throw Exception;
        var oldMap = state.cachedProductFields;
        oldMap ??= {};
        oldMap[event.productId] = productFields;
        emit(
          state.copyWith(
            // productFields: productFields,
            cachedProductFields: oldMap,
            states: DatabaseStates.fieldsFetched,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.fieldsNotFetched));
        rethrow;
      }
    });

    // Currencies------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    // fetch All Currencies
    on<DatabaseEventFetchAllCurrencies>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventFetchAllCurrencies fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        final allCurrencies = await databaseHandler.fetchAllCurencies();
        emit(
          state.copyWith(
            currencies: allCurrencies,
            states: DatabaseStates.currenciesFetched,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.currenciesNotFetched));
        rethrow;
      }
    });

    //Featured Products ---------------------------------------------------------------------------------------------------------------
    //fetch all featured products
    on<DatabaseEventFetchAllFeaturedProducts>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventFetchAllFeaturedProducts fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        final featuredProductIds = await databaseHandler.fetchAllFeaturedProducts();
        List<Product> featuredProducts = [];
        for (var productId in featuredProductIds) {
          featuredProducts.add(
            state.products!.firstWhere((product) => product.id == productId),
          );
        }

        emit(
          state.copyWith(
            featuredProducts: featuredProducts,
            states: DatabaseStates.featuedProductsFetched,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.featuedProductsNotFetched));
        rethrow;
      }
    });

    //User Preferences -------------------------------------------------------------------------------------------
    //fetch user preferences
    on<DatabaseEventFetchUserPreferences>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventFetchUserPreferences fired');
      developer.log('---');
      try {
        emit(
          state.copyWith(
            userPreferences: [],
            states: DatabaseStates.dbLoading,
          ),
        );
        final userPreferenceIds = await databaseHandler.fetchUserPreferences(
          userId: event.userId,
        );
        List<Product> userPreferenceProducts = [];
        for (var productId in userPreferenceIds) {
          userPreferenceProducts.add(
            state.products!.firstWhere((product) => product.id == productId),
          );
        }
        emit(
          state.copyWith(
            userPreferences: userPreferenceProducts,
            states: DatabaseStates.userPreferencesFetched,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.userPreferencesNotFetched));
        rethrow;
      }
    });

    //add user preference
    on<DatabaseEventAddUserPreference>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventAddUserPreference fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        await databaseHandler.addUserPreference(
          userId: event.userId,
          productId: event.product.id,
        );
        List<Product> newPreference = List<Product>.of(state.userPreferences ?? []);
        newPreference.add(event.product);
        emit(
          state.copyWith(
            userPreferences: newPreference,
            states: DatabaseStates.userPreferencesAdded,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.userPreferencesNotAdded));
        rethrow;
      }
    });

    //delete user preference
    on<DatabaseEventDeleteUserPreference>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventDeleteUserPreference fired');
      developer.log('---');
      try {
        emit(state.copyWith(states: DatabaseStates.dbLoading));
        await databaseHandler.deleteUserPreference(
          userId: event.userId,
          productId: event.product.id,
        );
        List<Product> deletedPreference = List<Product>.of(state.userPreferences ?? []);
        deletedPreference.removeWhere(
          (product) => product.id == event.product.id,
        );
        emit(
          state.copyWith(
            userPreferences: deletedPreference,
            states: DatabaseStates.userPreferencesDeleted,
          ),
        );
      } catch (e) {
        emit(state.copyWith(states: DatabaseStates.userPreferencesNotDeleted));
        rethrow;
      }
    });

    _authSubscription = _authInterface.userStream.listen((user) {
      add(DatabaseEventFlushUserData());
      add(DatabaseEventInitialize(currentUser: user));
    });

    on<DatabaseEventGetProductCardTintColor>((event, emit) async {
      developer.log('---');
      developer.log('--- DatabaseEventGetProductCardTintColor fired');
      developer.log('---');
      if (state.cachedProductImageDominantColor?.containsKey(event.product.id) == true ||
          !_attemptedTintColorProductIds.add(event.product.id)) {
        return;
      }
      try {
        CachedNetworkImageProvider? cachedNetworkImageProvider = CachedNetworkImageProvider(
          ImageUrl.productSmall(event.product.imageUrl),
        );
        final futureOfColor = MaterialColorExtractor.extractColorScheme(
          imageProvider: cachedNetworkImageProvider,
        );
        final colorInt = await futureOfColor;
        if (colorInt == null) return;
        final updatedMap = Map<String, int>.from(state.cachedProductImageDominantColor ?? const <String, int>{});
        updatedMap[event.product.id] = colorInt;
        emit(state.copyWith(cachedProductImageDominantColor: updatedMap));
      } catch (e, stackTrace) {
        developer.log(
          'Failed to extract tint color for product ${event.product.id}',
          name: 'DatabaseBloc',
          error: e,
          stackTrace: stackTrace,
        );
        return;
      }
    });
  }

  @override
  Future<void> close() {
    _authSubscription.cancel();
    return super.close();
  }
}
