import 'dart:convert'; // REQUIRED FOR THE JSON ENCODE FIX
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_inner_database_handler.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/currencies_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/backend/supabase/supabase_graphql_client.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:retry/retry.dart';
import 'package:flutter/foundation.dart';

class AdminOuterDatabaseHandlerWithSupabase implements AdminInnerDatabaseHandler {
  final GraphQLClient _client;
  final RetryOptions retryer;

  AdminOuterDatabaseHandlerWithSupabase({GraphQLClient? client, RetryOptions? retryOptions})
    : _client = client ?? SupabaseGraphQLClient.client,
      retryer = retryOptions ?? const RetryOptions(maxAttempts: 3, delayFactor: Duration(milliseconds: 500));

  Future<QueryResult> _mutateAndCheck(MutationOptions options) async {
    return await retryer.retry(() async {
      final result = await _client.mutate(options);

      if (result.hasException) {
        debugPrint('Supabase GraphQL Error: ${result.exception.toString()}');
        throw Exception(result.exception.toString());
      }
      return result;
    });
  }

  // ================= PRODUCTS =================

  @override
  Future<void> addProductAdmin({required Product product}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID, $name: String!, $description: String!, $imageUrl: String!, $currencies: String!) {
            insertIntoproductCollection(objects: [{
              id: $id, name: $name, description: $description, imageUrl: $imageUrl, currencies: $currencies
            }]) { affectedCount }
          }
        '''),
        variables: {
          'id': product.id.isEmpty ? null : product.id,
          'name': product.name,
          'description': product.description,
          'imageUrl': product.image,
          'currencies': product.currencies,
        },
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToAddTheProduct');
    }
  }

  @override
  Future<void> deleteProductAdmin({required Product product}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!) {
            deleteFromproductCollection(filter: { id: { eq: $id } }) { affectedCount }
          }
        '''),
        variables: {'id': product.id},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToDeleteTheProduct');
    }
  }

  @override
  Future<void> updateProductAdmin({required Product product}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!, $set: productUpdateInput!) {
            updateproductCollection(filter: { id: { eq: $id } }, set: $set) { affectedCount }
          }
        '''),
        variables: {
          'id': product.id,
          'set': {
            'imageUrl': product.image,
            'name': product.name,
            'description': product.description,
          },
        },
      );
      await _mutateAndCheck(options);
    } catch (e) {
      rethrow;
    }
  }

  // ================= FIELDS =================

  @override
  Future<void> addProductFieldAdmin({required ProductField field}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($productId: UUID!, $order: Int!, $fieldName: String!, $isPriceImage: Boolean!, $handler: String!, $priceImages: JSON, $expectedData: [String!]) {
            insertIntoproductFieldCollection(objects: [{
              productId: $productId, order: $order, fieldName: $fieldName, 
              isPriceImage: $isPriceImage, handler: $handler, 
              priceImages: $priceImages, expectedData: $expectedData
            }]) { affectedCount }
          }
        '''),
        variables: {
          'productId': field.productId,
          'order': field.order,
          'fieldName': field.fieldName,
          'isPriceImage': field.isPriceImage,
          'handler': field.handler,
          // MAGIC FIX: Stringify the map so pg_graphql handles it correctly
          'priceImages': field.priceImages != null ? jsonEncode(field.priceImages) : null,
          'expectedData': field.expectedData,
        },
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToAddTheField');
      rethrow;
    }
  }

  @override
  Future<void> deleteProductFieldAdmin({required ProductField field}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!) {
            deleteFromproductFieldCollection(filter: { id: { eq: $id } }) { affectedCount }
          }
        '''),
        variables: {'id': field.id},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToDeleteTheField');
      rethrow;
    }
  }

  @override
  Future<void> updateProductFieldAdmin({required ProductField field}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!, $set: productFieldUpdateInput!) {
            updateproductFieldCollection(filter: { id: { eq: $id } }, set: $set) { affectedCount }
          }
        '''),
        variables: {
          'id': field.id,
          'set': {
            'order': field.order,
            'fieldName': field.fieldName,
            'isPriceImage': field.isPriceImage,
            // MAGIC FIX: Stringify the map so pg_graphql handles it correctly
            'priceImages': field.priceImages != null ? jsonEncode(field.priceImages) : null,
            'expectedData': field.expectedData,
          },
        },
      );
      await _mutateAndCheck(options);
    } catch (e) {
      rethrow;
    }
  }

  // ================= CURRENCIES =================

  @override
  Future<void> addCurrenciesAdmin({required Currencies currencies}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($name: String!, $mainCurrency: String!, $rub: Float!, $usd: Float!) {
            insertIntocurrenciesCollection(objects: [{
              name: $name, main_currency: $mainCurrency, rub: $rub, usd: $usd
            }]) { affectedCount }
          }
        '''),
        variables: {
          'name': currencies.name,
          'mainCurrency': currencies.mainCurrency,
          'rub': currencies.rub,
          'usd': currencies.usd,
        },
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToAddTheCurrencies');
      rethrow;
    }
  }

  @override
  Future<void> deleteCurrenciesAdmin({required Currencies currencies}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!) { deleteFromcurrenciesCollection(filter: { id: { eq: $id } }) { affectedCount } }
        '''),
        variables: {'id': currencies.id},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToDeleteTheCurrencies');
      rethrow;
    }
  }

  // ================= PREFERENCES & FEATURED =================

  @override
  Future<void> addFeaturedProductAdmin({required String productId}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(
          r''' mutation($fId: UUID!) { insertIntofeatured_productCollection(objects: [{ featured_product_id: $fId }]) { affectedCount } } ''',
        ),
        variables: {'fId': productId},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToAddFeaturedProduct');
      rethrow;
    }
  }

  @override
  Future<void> deleteFeaturedProductAdmin({required String productId}) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(
          r''' mutation($fId: UUID!) { deleteFromfeatured_productCollection(filter: { featured_product_id: { eq: $fId } }) { affectedCount } } ''',
        ),
        variables: {'fId': productId},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToDeleteFeaturedProduct');
      rethrow;
    }
  }

  @override
  Future<void> updateProductFieldSwapImageFieldAdmin({
    required ProductField oldImageField,
    required ProductField newImageField,
  }) {
    throw UnimplementedError();
  }
}
