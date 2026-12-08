import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stackfood_multivendor_driver/common/models/response_model.dart';
import 'package:stackfood_multivendor_driver/api/api_client.dart';
import 'package:stackfood_multivendor_driver/feature/my_account/domain/models/wallet_payment_model.dart';
import 'package:stackfood_multivendor_driver/feature/my_account/domain/repositories/my_account_repository_interface.dart';
import 'package:stackfood_multivendor_driver/helper/route_helper.dart';
import 'package:stackfood_multivendor_driver/util/app_constants.dart';

class MyAccountRepository implements MyAccountRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  MyAccountRepository({
    required this.apiClient,
    required this.sharedPreferences,
  });

  @override
  Future<ResponseModel> makeCollectCashPayment(
    double amount,
    String paymentGatewayName,
  ) async {
    if (paymentGatewayName == 'offline_payment') {
      // Cash Collect must wait for an admin decision. The request endpoint
      // creates a pending item and intentionally leaves the wallet untouched.
      final response = await apiClient.postData(
        AppConstants.cashCollectRequestUri,
        {'amount': amount, 'token': _getUserToken()},
        handleError: false,
      );
      if (response.statusCode == 200) {
        Get.back();
        return ResponseModel(
          true,
          _responseMessage(response, 'Cash Collect request submitted'),
        );
      }
      return ResponseModel(
        false,
        _responseMessage(response, response.statusText),
      );
    }
    ResponseModel responseModel;
    Response response = await apiClient
        .postData(AppConstants.makeCollectedCashPaymentUri, {
          "amount": amount,
          "payment_gateway": paymentGatewayName,
          "callback": RouteHelper.success,
          "token": _getUserToken(),
        });
    if (response.statusCode == 200) {
      final dynamic redirectValue = response.body is Map
          ? response.body['redirect_link']
          : null;
      final String redirectUrl = redirectValue?.toString().trim() ?? '';
      Get.back();
      if (redirectUrl.isEmpty) {
        // Offline/Cash Collect responses are already recorded by the API and
        // intentionally do not contain a hosted checkout URL.
      } else if (GetPlatform.isWeb) {
        // html.window.open(redirectUrl,"_self");
      } else {
        Get.toNamed(RouteHelper.getPaymentRoute(redirectUrl));
      }
      responseModel = ResponseModel(
        true,
        response.body is Map
            ? (response.body['message']?.toString() ??
                  'Payment request submitted')
            : 'Payment request submitted',
      );
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    return responseModel;
  }

  String _responseMessage(Response response, String? fallback) {
    final dynamic body = response.body;
    if (body is Map) {
      final dynamic message = body['message'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
      final dynamic errors = body['errors'];
      if (errors is List && errors.isNotEmpty && errors.first is Map) {
        final dynamic errorMessage = (errors.first as Map)['message'];
        if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
          return errorMessage.toString();
        }
      }
    }
    return fallback?.trim().isNotEmpty == true
        ? fallback!
        : 'Something went wrong';
  }

  @override
  Future<ResponseModel> makeWalletAdjustment() async {
    ResponseModel responseModel;
    Response response = await apiClient.postData(
      AppConstants.makeWalletAdjustmentUri,
      {'token': _getUserToken()},
      handleError: false,
    );
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, 'wallet_adjustment_successfully'.tr);
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    return responseModel;
  }

  @override
  Future<List<Transactions>?> getList() async {
    List<Transactions>? transactions;
    Response response = await apiClient.getData(
      '${AppConstants.walletPaymentListUri}?token=${_getUserToken()}',
    );
    if (response.statusCode == 200) {
      transactions = [];
      WalletPaymentModel walletPaymentModel = WalletPaymentModel.fromJson(
        response.body,
      );
      transactions.addAll(walletPaymentModel.transactions!);
    }
    return transactions;
  }

  String _getUserToken() {
    return sharedPreferences.getString(AppConstants.token) ?? "";
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int id) {
    throw UnimplementedError();
  }

  @override
  Future get(int id) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body) {
    throw UnimplementedError();
  }
}
