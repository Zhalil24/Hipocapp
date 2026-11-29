import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:vexana/vexana.dart';
import '../../init/config/app_environment.dart';
import '../../state/container/product_satate_items.dart';

/// Product network manager
final class ProductNetworkManager extends NetworkManager<EmptyModel> {
  ProductNetworkManager.base()
      : super(
          options: BaseOptions(
            baseUrl: AppEnvironmentItems.baseUrl.value,
          ),
        ) {
    interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Refreshed first when it is about to expire.
        final token = await ProductStateItems.sessionManager.freshAccessToken();
        if (token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        // A token that expired early or was revoked: try once more with a new one.
        if (error.response?.statusCode == HttpStatus.unauthorized && request.extra['retried'] != true) {
          final session = ProductStateItems.sessionManager;
          if (await session.refresh()) {
            request.extra['retried'] = true;
            final token = (await session.current())?.token ?? '';
            request.headers['Authorization'] = 'Bearer $token';
            try {
              return handler.resolve(await Dio(BaseOptions(baseUrl: request.baseUrl)).fetch<dynamic>(request));
            } on DioException catch (retryError) {
              return handler.next(retryError);
            }
          }
        }
        handler.next(error);
      },
    ));
  }

  /// Handle Error
  /// [onErrorStatus] is error status code [HttpStatus]
  void listenErrorState({required ValueChanged<int> onErrorStatus}) {
    interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        onErrorStatus(error.response?.statusCode ?? HttpStatus.notFound);
        handler.next(error);
      },
    ));
  }
}
