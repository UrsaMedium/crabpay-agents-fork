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

  // Matches the numeric-string format used in the database (e.g. "180", "0.989").
  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  List<Map<String, dynamic>> _fieldInputObjects(
    String fieldId,
    Map<String, String>? fieldInputList,
  ) {
    final entries = fieldInputList?.entries.toList() ?? const [];
    return [
      for (var i = 0; i < entries.length; i++)
        {
          'product_field_id': fieldId,
          'value': entries[i].key,
          'value_ru': entries[i].value,
          'order_to_display': i * 10,
        },
    ];
  }

  List<Map<String, dynamic>> _priceImageObjects(
    String fieldId,
    Map<String, double>? priceImages,
  ) {
    final entries = priceImages?.entries.toList() ?? const [];
    return [
      for (final entry in entries)
        {
          'product_field_id': fieldId,
          'nominal': entry.key,
          'value': _formatNumber(entry.value),
        },
    ];
  }

  // ================= PRODUCTS =================

  @override
  Future<void> addProductAdmin({required Product product}) async {
    try {
      final object = <String, dynamic>{
        'name': product.name,
        'image_url': product.imageUrl,
        'category': product.category,
        'ad_price': _formatNumber(product.adPrice),
        'description_ru': product.descriptionRu,
        'description_eng': product.descriptionEng,
        'short_description_ru': product.shortDescriptionRu,
        'short_description_eng': product.shortDescriptionEng,
      };
      if (product.id.isNotEmpty) object['id'] = product.id;

      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($object: productInsertInput!) {
            insertIntoproductCollection(objects: [$object]) { affectedCount }
          }
        '''),
        variables: {'object': object},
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
            'name': product.name,
            'image_url': product.imageUrl,
            'category': product.category,
            'ad_price': _formatNumber(product.adPrice),
            'description_ru': product.descriptionRu,
            'description_eng': product.descriptionEng,
            'short_description_ru': product.shortDescriptionRu,
            'short_description_eng': product.shortDescriptionEng,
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
      final object = <String, dynamic>{
        'product_id': field.productId,
        'order_to_display': field.orderToDisplay,
        'field_name': field.fieldName,
        'field_name_ru': field.fieldNameRu,
        'is_price_image': field.isPriceImage,
        'handler': field.handler,
        'field_description_ru': field.fieldDescriptionRu,
        'field_description_eng': field.fieldDescriptionEng,
      };
      if (field.id.isNotEmpty) object['id'] = field.id;

      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($object: product_fieldInsertInput!) {
            insertIntoproduct_fieldCollection(objects: [$object]) {
              affectedCount
              records { id }
            }
          }
        '''),
        variables: {'object': object},
      );
      final result = await _mutateAndCheck(options);

      final records = result.data?['insertIntoproduct_fieldCollection']['records'] as List? ?? [];
      final fieldId = records.isEmpty ? null : records.first['id'] as String?;
      if (fieldId == null) throw Exception('Failed to read inserted product field id');

      final fieldInputList = field.fieldInputList;
      final hasInputList = fieldInputList != null && fieldInputList.isNotEmpty;
      final priceImages = field.priceImages;
      final hasPrices = field.isPriceImage && priceImages != null && priceImages.isNotEmpty;
      if (!hasInputList && !hasPrices) return;

      final declarations = <String>[];
      final mutations = StringBuffer();
      if (hasInputList) {
        declarations.add(r'$inputObjects: [field_input_listInsertInput!]!');
        mutations.write(
          'insertIntofield_input_listCollection(objects: \$inputObjects) { affectedCount }',
        );
      }
      if (hasPrices) {
        declarations.add(r'$priceObjects: [price_imageInsertInput!]!');
        mutations.write(
          'insertIntoprice_imageCollection(objects: \$priceObjects) { affectedCount }',
        );
      }

      final childrenOptions = MutationOptions(
        document: gql(
          'mutation(${declarations.join(', ')}) { ${mutations.toString()} }',
        ),
        variables: {
          if (hasInputList) 'inputObjects': _fieldInputObjects(fieldId, fieldInputList),
          if (hasPrices) 'priceObjects': _priceImageObjects(fieldId, priceImages),
        },
      );
      await _mutateAndCheck(childrenOptions);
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
            deleteFromproduct_fieldCollection(filter: { id: { eq: $id } }) { affectedCount }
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
      final fieldInputList = field.fieldInputList;
      final hasInputList = fieldInputList != null && fieldInputList.isNotEmpty;
      final priceImages = field.priceImages;
      final hasPrices = field.isPriceImage && priceImages != null && priceImages.isNotEmpty;

      final declarations = <String>['\$id: UUID!', '\$set: product_fieldUpdateInput!'];
      final mutations = StringBuffer(
        r'''
          updateproduct_fieldCollection(filter: { id: { eq: $id } }, set: $set) { affectedCount }
          deleteFromfield_input_listCollection(filter: { product_field_id: { eq: $id } }, atMost: 500) { affectedCount }
          deleteFromprice_imageCollection(filter: { product_field_id: { eq: $id } }, atMost: 500) { affectedCount }
        ''',
      );
      if (hasInputList) {
        declarations.add(r'$inputObjects: [field_input_listInsertInput!]!');
        mutations.write(
          'insertIntofield_input_listCollection(objects: \$inputObjects) { affectedCount }',
        );
      }
      if (hasPrices) {
        declarations.add(r'$priceObjects: [price_imageInsertInput!]!');
        mutations.write(
          'insertIntoprice_imageCollection(objects: \$priceObjects) { affectedCount }',
        );
      }

      final MutationOptions options = MutationOptions(
        document: gql(
          'mutation(${declarations.join(', ')}) { ${mutations.toString()} }',
        ),
        variables: {
          'id': field.id,
          'set': {
            'order_to_display': field.orderToDisplay,
            'field_name': field.fieldName,
            'field_name_ru': field.fieldNameRu,
            'is_price_image': field.isPriceImage,
            'handler': field.handler,
            'field_description_ru': field.fieldDescriptionRu,
            'field_description_eng': field.fieldDescriptionEng,
          },
          if (hasInputList) 'inputObjects': _fieldInputObjects(field.id, fieldInputList),
          if (hasPrices) 'priceObjects': _priceImageObjects(field.id, priceImages),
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
    // TODO(admin): implement the swap-image-field flow (currently an UnimplementedError stub).
    throw UnimplementedError();
  }
}
