import 'dart:convert';
import 'dart:async';
import 'package:crabpay/core/app_services/app_lifecycle.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/common/paginated_result_data_model.dart';
import 'package:crabpay/core/backend/connection_monitoring/inner_monitor/inner_connection_monitor.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/cart_item_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/data_models/pending_order_model.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/inner_cart_handler.dart';
import 'package:crabpay/core/backend/supabase/supabase_graphql_client.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:retry/retry.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OuterCartHandlerWithSupabase implements InnerCartHandler {
  final GraphQLClient _client;
  final RetryOptions retryer;
  final SupabaseClient? _supabaseClient;

  //streaming---------------------------------------------
  StreamSubscription? _appLifecycleSub;
  final InnerConnectionMonitor _connectionMonitor;
  late final StreamSubscription<ServerConnectionStatus> _statusSub;
  StreamSubscription? _supabaseSubToStreamUserCartItemAmount;
  StreamSubscription? _pendingOrderSub;
  String? _activeUserId;

  final _userCartItemAmountController = StreamController<int>.broadcast();
  final _pendingOrderController = StreamController<List<PendingOrder>>.broadcast();

  final AppLifecycleService _appLifecycleService;
  OuterCartHandlerWithSupabase({
    required AppLifecycleService appLifecycleService,

    required InnerConnectionMonitor connectionMonitor,
    GraphQLClient? client,
    SupabaseClient? supabaseClient,
    RetryOptions? retryOptions,
  }) : _appLifecycleService = appLifecycleService,
       _connectionMonitor = connectionMonitor,
       _client = client ?? SupabaseGraphQLClient.client,
       _supabaseClient = supabaseClient,
       retryer = retryOptions ?? const RetryOptions(maxAttempts: 3, delayFactor: Duration(milliseconds: 500)) {
    _initConncetionMonitor();
    _initAppLifecycleService();
  }

  void _initAppLifecycleService() {
    _appLifecycleSub = _appLifecycleService.appStateStream.listen((state) {
      if (state == AppState.active && _activeUserId != null) {
        _connectToPendingOrder(_activeUserId!);
        _connectToSupabase(_activeUserId!);
      } else if (state == AppState.paused) {
        _disconnectFromSupabase();
        _closeSubPendingOrders();
      }
    });
  }

  void _initConncetionMonitor() {
    _statusSub = _connectionMonitor.statusStream.listen((connectionStatus) {
      if (connectionStatus == ServerConnectionStatus.online && _activeUserId != null) {
        _connectToPendingOrder(_activeUserId!);
        _connectToSupabase(_activeUserId!);
      } else if (connectionStatus == ServerConnectionStatus.offline) {
        _disconnectFromSupabase();
        _closeSubPendingOrders();
      }
    });
  }

  @override
  Stream<List<PendingOrder>> streamPendingOrders(String userId) {
    _activeUserId = userId;
    _closeSubPendingOrders();
    _connectToPendingOrder(userId);

    return _pendingOrderController.stream;
  }

  void _connectToPendingOrder(String userId) {
    if (_pendingOrderSub != null) return;

    try {
      final supabase = _supabaseClient ?? Supabase.instance.client;
      _pendingOrderSub = supabase
          .from('user_pending_payments_table')
          .stream(primaryKey: ['payment_id', 'user_id'])
          .eq('user_id', userId)
          .map<List<PendingOrder>>((rows) {
            if (rows.isEmpty) return [];
            List<PendingOrder> pendingOrders = [];
            for (var row in rows) {
              pendingOrders.add(
                PendingOrder(
                  paymentId: row['payment_id'] as String,
                  userId: row['user_id'] as String,
                  paymentLink: (row['payment_link'] as String?) ?? '',
                  totalPrice: 0,
                  cartItems: [],
                ),
              );
            }
            return pendingOrders;
          })
          .handleError(
            (Object error) => _pendingOrderController.addError(error),
          )
          .listen(
            (pendingOrders) => _pendingOrderController.add(pendingOrders),
            onError: (e) => _pendingOrderController.addError(e),
          );
    } catch (e) {
      _pendingOrderController.addError(e);
    }
  }

  void _closeSubPendingOrders() {
    _pendingOrderSub?.cancel();
    _pendingOrderSub = null;
  }

  @override
  Stream<int> streamUserCartItemAmount(String userId) {
    _activeUserId = userId;

    _disconnectFromSupabase();
    _connectToSupabase(userId);

    return _userCartItemAmountController.stream;
  }

  void _connectToSupabase(String userId) {
    if (_supabaseSubToStreamUserCartItemAmount != null) return;

    try {
      final supabase = _supabaseClient ?? Supabase.instance.client;

      _supabaseSubToStreamUserCartItemAmount = supabase
          .from('of_user_cart_item_counter')
          .stream(primaryKey: ['user_id'])
          .eq('user_id', userId)
          .map((List<Map<String, dynamic>> rows) {
            if (rows.isEmpty) return 0;
            final rawCount = rows.first['user_cart_item_count'];
            return (rawCount as num?)?.toInt() ?? 0;
          })
          .handleError((Object error, _) {
            _userCartItemAmountController.addError(error);
          })
          .listen(
            (itemCount) {
              _userCartItemAmountController.add(itemCount);
            },
            onError: (error) {
              _userCartItemAmountController.addError(error);
            },
          );
    } catch (e) {
      _userCartItemAmountController.addError(e);
    }
  }

  void _disconnectFromSupabase() {
    _supabaseSubToStreamUserCartItemAmount?.cancel();
    _supabaseSubToStreamUserCartItemAmount = null;
  }

  void dispose() {
    _disconnectFromSupabase();
    _appLifecycleSub?.cancel();
    _userCartItemAmountController.close();
    _pendingOrderController.close();
    _pendingOrderSub?.cancel();
    _supabaseSubToStreamUserCartItemAmount?.cancel();
    _statusSub.cancel();
  }
  //streaming---------------------------------------------

  Future<QueryResult> _mutateAndCheck(MutationOptions options) async {
    return await retryer.retry(() async {
      final result = await _client.mutate(options);

      if (result.hasException) {
        debugPrint(
          'Supabase Cart GraphQL Error: ${result.exception.toString()}',
        );
        throw Exception(result.exception.toString());
      }
      return result;
    });
  }

  List<CartItem> _dataCasting(List<dynamic> edges) {
    return edges.map((edge) {
      final item = edge['node'];
      final dynamic rawPurchaseData = item['purchase_data'] ?? {};
      final dynamic rawCreatedAt = item['created_at'];
      final dynamic rawStatusChangedAt = item['status_changed_at'];

      DateTime? paredCreatedAt;
      DateTime? parsedStatusChangedAt;

      if (rawCreatedAt != null && rawCreatedAt is String && rawCreatedAt.isNotEmpty) {
        paredCreatedAt = DateTime.parse(rawCreatedAt).toLocal();
      }

      if (rawStatusChangedAt != null && rawStatusChangedAt is String && rawStatusChangedAt.isNotEmpty) {
        parsedStatusChangedAt = DateTime.parse(rawStatusChangedAt).toLocal();
      }

      final Map<String, dynamic> decodedPurchaseData = rawPurchaseData is String
          ? jsonDecode(rawPurchaseData)
          : Map<String, dynamic>.from(rawPurchaseData);

      final Map<String, String> finalPurchaseData = decodedPurchaseData.map(
        (k, v) => MapEntry(k, v.toString()),
      );
      return CartItem(
        id: item['id'],
        userId: item['user_id'],
        userName: item['user_name'],
        productId: item['product_id'],
        productName: item['product_name'],
        purchaseData: finalPurchaseData,
        currency: item['currency'],
        checkoutPrice: (item['checkout_price'] as num).toDouble(),
        status: item['status'],
        comment: item['comment'],
        paymentId: item['payment_id'],
        paymentLink: item['payment_link'],
        createdAt: paredCreatedAt ?? DateTime(0),
        statusChangedAt: parsedStatusChangedAt,
      );
    }).toList();
  }

  @override
  Future<List<CartItem>> fetchCartItemsToBuy(String userId) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($userId: String!) {
            cart_itemCollection(
              first: 128, 
              orderBy: [{ created_at: DescNullsLast }],
              filter: { 
                user_id: { eq: $userId }, 
                status: { in: ["created", "failed"] } 
              }
            ) {
              edges {
                node { id, user_id, user_name, product_id, product_name, purchase_data, currency, checkout_price, status, comment, payment_id, created_at, status_changed_at }
              }
            }
          }
        '''),
        variables: {'userId': userId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final nodes = result.data?['cart_itemCollection']['edges'] as List? ?? [];
      return _dataCasting(nodes);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchCartItems');
      rethrow;
    }
  }

  @override
  Future<PaginatedResult<String>> fetchNotDeliveredOrdersIds(
    String userId, {
    String? pageToken,
  }) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($userId: String!, $afterCursor: Cursor) {
            userUniquePaymentCollection(
              first: 4,
              after: $afterCursor,
              orderBy: [{ latest_created_at: DescNullsLast }],
              filter: { 
                user_id: { eq: $userId }
                status: { neq: "delivered" }
              }
            ) {
              pageInfo {
                endCursor
                hasNextPage
              }
              edges {
                node { 
                  payment_id 
                }
              }
            }
          }
        '''),
        variables: {'userId': userId, 'afterCursor': pageToken},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final collection = result.data?['userUniquePaymentCollection'] ?? {};
      final pageInfo = collection['pageInfo'] ?? {};
      final edges = collection['edges'] as List? ?? [];

      final List<String> paymentIds = edges
          .map((edge) => edge['node']['payment_id'] as String?)
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toList();

      return PaginatedResult<String>(
        objects: paymentIds,
        hasMore: (pageInfo['hasNextPage'] as bool?) ?? false,
        nextPageToken: pageInfo['endCursor'] as String?,
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToLoadOrderHistory');
      rethrow;
    }
  }

  @override
  Future<PaginatedResult<String>> fetchSearchedOrdersIds({
    required String userId,
    String? pageToken,
    DateTime? fromDate,
    DateTime? toDate,
    String? orderId,
  }) async {
    try {
      int currentOffset = 0;
      if (pageToken != null && pageToken.isNotEmpty) {
        currentOffset = int.tryParse(pageToken) ?? 0;
      }

      final StringBuffer signatureVariables = StringBuffer(
        '\$userId: String!, \$offset: Int!',
      );
      final StringBuffer filterBlock = StringBuffer('user_id: { eq: \$userId }');

      final Map<String, dynamic> variables = {
        'userId': userId,
        'offset': currentOffset,
      };

      if (orderId != null && orderId.trim().isNotEmpty) {
        signatureVariables.write(', \$orderId: String!');
        filterBlock.write(', payment_id: { eq: \$orderId }');
        variables['orderId'] = orderId.trim();
      }

      if (fromDate != null || toDate != null) {
        filterBlock.write(', latest_created_at: { ');

        if (fromDate != null) {
          signatureVariables.write(', \$fromDate: Datetime!');
          filterBlock.write('gte: \$fromDate ');
          variables['fromDate'] = fromDate.toUtc().toIso8601String();
        }

        if (toDate != null) {
          if (fromDate != null) filterBlock.write(', ');
          signatureVariables.write(', \$toDate: Datetime!');
          filterBlock.write('lte: \$toDate ');
          variables['toDate'] = toDate.toUtc().toIso8601String();
        }

        filterBlock.write('}');
      }

      final String queryDocument =
          '''
        query(${signatureVariables.toString()}) {
          userUniquePaymentCollection(
            first: 500,
            offset: \$offset,
            orderBy: [{ latest_created_at: DescNullsLast }],
            filter: {
              ${filterBlock.toString()}
            }
          ) {
            edges {
              node {
                payment_id
              }
            }
          }
        }
      ''';

      final QueryOptions options = QueryOptions(
        document: gql(queryDocument),
        variables: variables,
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final collection = result.data?['userUniquePaymentCollection'] ?? {};
      final edges = collection['edges'] as List? ?? [];

      final List<String> paymentIds = edges
          .map((edge) => edge['node']['payment_id'] as String?)
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toList();

      // 6. Calculate manual pagination bounds based on offset length
      final bool hasMore = edges.length == 4;
      final String? nextToken = hasMore ? (currentOffset + 4).toString() : null;

      return PaginatedResult<String>(
        objects: paymentIds,
        hasMore: hasMore,
        nextPageToken: nextToken,
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFilterOrderHistory');
      rethrow;
    }
  }

  @override
  Future<PaginatedResult<String>> fetchDeliveredOrdersIds(
    String userId, {
    String? pageToken,
  }) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($userId: String!, $afterCursor: Cursor) {
            userUniquePaymentCollection(
              first: 4,
              after: $afterCursor,
              orderBy: [{ latest_created_at: DescNullsLast }],
              filter: { 
                user_id: { eq: $userId }
                status: { eq: "delivered" }
              }
            ) {
              pageInfo {
                endCursor
                hasNextPage
              }
              edges {
                node { 
                  payment_id 
                }
              }
            }
          }
        '''),
        variables: {'userId': userId, 'afterCursor': pageToken},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final collection = result.data?['userUniquePaymentCollection'] ?? {};
      final pageInfo = collection['pageInfo'] ?? {};
      final edges = collection['edges'] as List? ?? [];

      final List<String> paymentIds = edges
          .map((edge) => edge['node']['payment_id'] as String?)
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toList();

      return PaginatedResult<String>(
        objects: paymentIds,
        hasMore: (pageInfo['hasNextPage'] as bool?) ?? false,
        nextPageToken: pageInfo['endCursor'] as String?,
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToLoadOrderHistory');
      rethrow;
    }
  }

  @override
  Future<List<CartItem>> fetchItemsOfOrder(
    String userId,
    String orderId,
  ) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($userId: String!, $orderId: String!) {
            cart_itemCollection(
              first: 128, 
              orderBy: [{ created_at: DescNullsLast }],
              filter: { 
                user_id: { eq: $userId },
                payment_id: { eq: $orderId }
              }
            ) {
              edges {
                node { 
                  id, 
                  user_id, 
                  user_name, 
                  product_id, 
                  product_name, 
                  purchase_data, 
                  currency, 
                  checkout_price, 
                  status, 
                  comment, 
                  payment_id,
                  created_at,
                  status_changed_at
                }
              }
            }
          }
        '''),
        variables: {'userId': userId, 'orderId': orderId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final nodes = result.data?['cart_itemCollection']['edges'] as List? ?? [];
      return _dataCasting(nodes);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchCartItems');
      rethrow;
    }
  }

  @override
  Future<void> deleteCartItem(String cartItemId) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!) { deleteFromcart_itemCollection(filter: { id: { eq: $id } }) { affectedCount } }
        '''),
        variables: {'id': cartItemId},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToDeleteTheCart');
      rethrow;
    }
  }

  @override
  Future<void> addCartItem(CartItem cartItem) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($userId: String!, $userName: String!, $productId: UUID!, $productName: String!, $purchaseData: JSON!, $currency: String!, $checkoutPrice: Float!, $status: String!, $comment: String) {
            insertIntocart_itemCollection(objects: [{
              user_id: $userId, user_name: $userName, product_id: $productId, product_name: $productName,
              purchase_data: $purchaseData, currency: $currency, checkout_price: $checkoutPrice, status: $status, comment: $comment
            }]) { affectedCount }
          }
        '''),
        variables: {
          'userId': cartItem.userId,
          'userName': cartItem.userName,
          'productId': cartItem.productId,
          'productName': cartItem.productName,
          'purchaseData': jsonEncode(cartItem.purchaseData),
          'currency': cartItem.currency,
          'checkoutPrice': cartItem.checkoutPrice,
          'status': cartItem.status,
          'comment': cartItem.comment,
        },
      );
      await _mutateAndCheck(options);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToAddTheCart');
      rethrow;
    }
  }

  @override
  Future<void> updateCartItem(
    List<CartItem> cartItems,
    AppAuthUser? user,
  ) async {
    try {
      if (user == null) {
        for (var item in cartItems) {
          final MutationOptions options = MutationOptions(
            document: gql(r'''
              mutation($id: UUID!, $status: String!, $time: Datetime!) {
                updatecart_itemCollection(
                  filter: { id: { eq: $id } }, 
                  set: { status: $status, status_changed_at: $time }
                ) { affectedCount }
              }
            '''),
            variables: {
              'id': item.id,
              'status': 'beingCheckedOut',
              'time': DateTime.now().toUtc().toIso8601String(),
            },
          );
          await _mutateAndCheck(options);
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<int> getProductCartItemAmount(String userId, String productId) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($uId: String!, $pId: UUID!) {
            of_user_of_product_cart_item_counterCollection(filter: { user_id: { eq: $uId }, product_id: { eq: $pId } }) {
              edges { node { product_cart_item_count } }
            }
          }
        '''),
        variables: {'uId': userId, 'pId': productId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));

      if (result.hasException) {
        debugPrint(
          'GraphQL Query Error (Product Cart Count): ${result.exception.toString()}',
        );
        throw Exception(result.exception.toString());
      }

      final nodes = result.data?['of_user_of_product_cart_item_counterCollection']['edges'] as List? ?? [];

      if (nodes.isEmpty) return 0;

      return nodes.first['node']['product_cart_item_count'] ?? 0;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> deleteLastAddedProductCartItem(
    String userId,
    String productId,
  ) async {
    try {
      final QueryOptions fetchOptions = QueryOptions(
        document: gql(r'''
          query($uId: String!, $pId: UUID!) {
            cart_itemCollection(
              filter: { user_id: { eq: $uId }, product_id: { eq: $pId }, status: { eq: "created" }}, 
              orderBy: [{ created_at: DescNullsLast }], 
              first: 1
            ) {
              edges { node { id } }
            }
          }
        '''),
        variables: {'uId': userId, 'pId': productId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final fetchResult = await retryer.retry(
        () => _client.query(fetchOptions),
      );
      if (fetchResult.hasException) throw fetchResult.exception!;
      final nodes = fetchResult.data?['cart_itemCollection']['edges'] as List? ?? [];

      if (nodes.isEmpty) return false;

      final targetId = nodes.first['node']['id'];

      final MutationOptions deleteOptions = MutationOptions(
        document: gql(r'''
          mutation($id: UUID!) {
            deleteFromcart_itemCollection(filter: { id: { eq: $id } }) { affectedCount }
          }
        '''),
        variables: {'id': targetId},
      );

      final deleteResult = await _mutateAndCheck(deleteOptions);
      final rowsDeleted = deleteResult.data?['deleteFromcart_itemCollection']['affectedCount'] ?? 0;

      return rowsDeleted > 0;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<CartItem>> fetchPendingCartItems(String paymentId) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(r'''
          query($paymentId: String!) {
            cart_itemCollection(
              first: 128, 
              orderBy: [{ created_at: DescNullsLast }],
              filter: { 
                payment_id: { eq: $paymentId },
              }
            ) {
              edges {
                node { id, user_id, user_name, product_id, product_name, purchase_data, currency, checkout_price, status, comment, payment_id, payment_link, created_at, status_changed_at }
              }
            }
          }
        '''),
        variables: {'paymentId': paymentId},
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final result = await retryer.retry(() => _client.query(options));
      if (result.hasException) throw result.exception!;

      final nodes = result.data?['cart_itemCollection']['edges'] as List? ?? [];
      return _dataCasting(nodes);
    } catch (e) {
      Fluttertoast.showToast(msg: 'failedToFetchPendingOrders');
      rethrow;
    }
  }

  @override
  Future<void> deleteOrder(String userId, PendingOrder order) async {
    if (userId.trim().isEmpty || order.paymentId.trim().isEmpty) return;

    try {
      final MutationOptions options = MutationOptions(
        document: gql(r'''
          mutation($userId: String!, $paymentId: String!) {
            deleteFromcart_itemCollection(
              filter: {
                user_id: { eq: $userId },
                payment_id: { eq: $paymentId }
              },
              atMost: 1000
            ) {
              affectedCount
            }
          }
        '''),
        variables: {'userId': userId, 'paymentId': order.paymentId},
      );
      await _mutateAndCheck(options);
    } catch (e) {
      rethrow;
    }
  }
}
