import 'dart:convert'; // REQUIRED FOR THE JSON ENCODE FIX
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/currencies_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/inner_database_handler.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/backend/supabase/supabase_graphql_client.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:retry/retry.dart';
import 'package:flutter/foundation.dart';

class OuterDatabaseHandlerWithSupabase implements InnerDatabaseHandler {
  final GraphQLClient _client;
  final RetryOptions retryer;

  OuterDatabaseHandlerWithSupabase({GraphQLClient? client, RetryOptions? retryOptions})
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
  Future<List<Product>?> fetchAllProducts() async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query {
            productCollection {
              edges {
                node { id, name, description, imageUrl, currencies, category }
              }
            }
          }
        '''),
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final nodes = result.data?['productCollection']['edges'] as List? ?? [];
      return nodes.map((edge) {
        final node = edge['node'];
        return Product(
          id: node['id'],
          name: node['name'],
          image: node['imageUrl'],
          description: node['description'],
          currencies: node['currencies'],
          category: node['category'],
        );
      }).toList();
    } catch (e) {
      debugPrint('Failed to fetch: $e');
      Fluttertoast.showToast(msg: 'failedToFetchProducts');
      return null;
    }
  }

  // ================= FIELDS =================

  @override
  Future<List<ProductField>?> fetchProductFields({
    required String productId,
  }) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($productId: UUID!) {
            productFieldCollection(filter: { productId: { eq: $productId } }) {
              edges {
                node { id, productId, order, fieldName, isPriceImage, handler, priceImages, expectedData }
              }
            }
          }
        '''),
        variables: {'productId': productId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final nodes = result.data?['productFieldCollection']['edges'] as List? ?? [];
      return nodes.map((edge) {
        final node = edge['node'];

        Map<String, double>? priceImagesMap;
        if (node['priceImages'] != null) {
          final dynamic rawImages = node['priceImages'];
          // Safely handles both Stringified JSON and mapped JSON from the server
          final Map<String, dynamic> decodedImages = rawImages is String
              ? jsonDecode(rawImages)
              : Map<String, dynamic>.from(rawImages);
          priceImagesMap = decodedImages.map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          );
        }

        List<String>? expectedDataList;
        if (node['expectedData'] != null && (node['expectedData'] as List).isNotEmpty) {
          expectedDataList = List<String>.from(node['expectedData']);
        }

        return ProductField(
          id: node['id'],
          productId: node['productId'],
          order: node['order'],
          fieldName: node['fieldName'],
          isPriceImage: node['isPriceImage'],
          handler: node['handler'],
          priceImages: priceImagesMap,
          expectedData: expectedDataList,
        );
      }).toList();
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchFields');
      rethrow;
    }
  }

  // ================= CURRENCIES =================

  @override
  Future<List<Currencies>?> fetchAllCurencies() async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query {
            currenciesCollection {
              edges { node { id, name, main_currency, rub, usd } }
            }
          }
        '''),
      );
      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;
      final nodes = result.data?['currenciesCollection']['edges'] as List? ?? [];
      return nodes.map((e) {
        final n = e['node'];
        return Currencies(
          id: n['id'],
          name: n['name'],
          mainCurrency: n['main_currency'],
          rub: (n['rub'] as num).toDouble(),
          usd: (n['usd'] as num).toDouble(),
        );
      }).toList();
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchCurrencies');
      rethrow;
    }
  }

  // ================= PREFERENCES & FEATURED =================

  @override
  Future<List<String>> fetchAllFeaturedProducts() async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(
          r''' query { featured_productCollection { edges { node { featured_product_id } } } } ''',
        ),
        fetchPolicy: FetchPolicy.networkOnly,
      );
      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;
      final nodes = result.data?['featured_productCollection']['edges'] as List? ?? [];
      return nodes.map((e) => e['node']['featured_product_id'] as String?).whereType<String>().toList();
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchFeaturedProducts');
      rethrow;
    }
  }

  @override
  Future<void> addUserPreference({
    required String userId,
    required String productId,
  }) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(
          r''' mutation($uId: String!, $pId: UUID!) { insertIntouser_preferenceCollection(objects: [{ user_id: $uId, favorite_product_id: $pId }]) { affectedCount } } ''',
        ),
        variables: {'uId': userId, 'pId': productId},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToAddUserPreference');
      rethrow;
    }
  }

  @override
  Future<List<String>> fetchUserPreferences({required String userId}) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(
          r''' query($uId: String!) { user_preferenceCollection(filter: { user_id: { eq: $uId } }) { edges { node { favorite_product_id } } } } ''',
        ),
        variables: {'uId': userId},
        fetchPolicy: FetchPolicy.networkOnly,
      );
      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;
      final nodes = result.data?['user_preferenceCollection']['edges'] as List? ?? [];
      return nodes.map((e) => e['node']['favorite_product_id'] as String?).whereType<String>().toList();
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchUserPreference');
      rethrow;
    }
  }

  @override
  Future<void> deleteUserPreference({
    required String userId,
    required String productId,
  }) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(
          r''' mutation($uId: String!, $pId: UUID!) { deleteFromuser_preferenceCollection(filter: { user_id: { eq: $uId }, favorite_product_id: { eq: $pId } }) { affectedCount } } ''',
        ),
        variables: {'uId': userId, 'pId': productId},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToDeleteUserPreference');
      rethrow;
    }
  }
}
