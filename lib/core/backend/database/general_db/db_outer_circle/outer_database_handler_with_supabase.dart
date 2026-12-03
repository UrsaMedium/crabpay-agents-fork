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
      final products = <Product>[];
      String? after;

      while (true) {
        final QueryOptions options = QueryOptions(
          document: gql(r'''
            query($after: Cursor) {
              productCollection(first: 100, after: $after) {
                pageInfo { hasNextPage endCursor }
                edges {
                  node {
                    id
                    name
                    image_url
                    category
                    ad_price
                    description_ru
                    description_eng
                    short_description_ru
                    short_description_eng
                  }
                }
              }
            }
          '''),
          variables: {'after': after},
          fetchPolicy: FetchPolicy.networkOnly,
        );

        final result = await retryer.retry(() => _client.query(options));
        if (result.hasException) throw result.exception!;

        final collection = result.data?['productCollection'] as Map<String, dynamic>?;
        final edges = collection?['edges'] as List? ?? [];
        for (final edge in edges) {
          final node = edge['node'];
          final rawAdPrice = node['ad_price'];
          final adPrice = double.tryParse(rawAdPrice.toString());
          if (adPrice == null) {
            debugPrint('Failed to parse product ad_price: $rawAdPrice');
          }
          products.add(
            Product(
              id: node['id'],
              name: node['name'],
              imageUrl: node['image_url'],
              category: node['category'],
              adPrice: adPrice ?? 0.0,
              descriptionRu: node['description_ru'],
              descriptionEng: node['description_eng'],
              shortDescriptionRu: node['short_description_ru'],
              shortDescriptionEng: node['short_description_eng'],
            ),
          );
        }

        final pageInfo = collection?['pageInfo'] as Map<String, dynamic>?;
        if (pageInfo?['hasNextPage'] != true) break;
        final endCursor = pageInfo?['endCursor'] as String?;
        if (endCursor == null || endCursor == after) break;
        after = endCursor;
      }

      return products;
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
            product_fieldCollection(
              first: 100
              filter: { product_id: { eq: $productId } }
              orderBy: [{ order_to_display: AscNullsLast }]
            ) {
              edges {
                node {
                  id
                  product_id
                  order_to_display
                  field_name
                  field_name_ru
                  is_price_image
                  handler
                  field_description_ru
                  field_description_eng
                  field_input_listCollection(
                    first: 100
                    orderBy: [{ order_to_display: AscNullsLast }]
                  ) {
                    edges { node { value value_ru } }
                  }
                  price_imageCollection(first: 100) {
                    edges { node { nominal value } }
                  }
                }
              }
            }
          }
        '''),
        variables: {'productId': productId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final nodes = result.data?['product_fieldCollection']['edges'] as List? ?? [];
      return nodes.map((edge) {
        final node = edge['node'];

        final inputEdges = node['field_input_listCollection']?['edges'] as List? ?? [];
        Map<String, String>? fieldInputList;
        if (inputEdges.isNotEmpty) {
          fieldInputList = <String, String>{
            for (final inputEdge in inputEdges) inputEdge['node']['value'] as String: inputEdge['node']['value_ru'] as String,
          };
        }

        final priceEdges = node['price_imageCollection']?['edges'] as List? ?? [];
        Map<String, double>? priceImagesMap;
        if (priceEdges.isNotEmpty) {
          priceImagesMap = <String, double>{};
          for (final priceEdge in priceEdges) {
            final priceNode = priceEdge['node'];
            final nominal = priceNode['nominal'] as String;
            final rawValue = priceNode['value'];
            final value = double.tryParse(rawValue.toString());
            if (value == null) {
              debugPrint('Failed to parse price_image.value for $nominal: $rawValue');
              continue;
            }
            priceImagesMap[nominal] = value;
          }
        }

        return ProductField(
          id: node['id'],
          productId: node['product_id'],
          orderToDisplay: node['order_to_display'],
          fieldName: node['field_name'],
          fieldNameRu: node['field_name_ru'],
          isPriceImage: node['is_price_image'],
          handler: node['handler'],
          fieldDescriptionRu: node['field_description_ru'] as String?,
          fieldDescriptionEng: node['field_description_eng'] as String?,
          priceImages: priceImagesMap,
          fieldInputList: fieldInputList,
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
