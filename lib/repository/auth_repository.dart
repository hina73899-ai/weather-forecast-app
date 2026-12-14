

import '../data/network/base_api_services.dart';
import '../data/network/network_api_services.dart';
import '../res/app_url.dart';

class AuthRepository {
  final BaseApiServices _apiServices = NetworkApiServices();

  Future<dynamic> loginApi(dynamic data) async {

    try{
      dynamic response = await _apiServices.getPostApiResponse(AppUrl.loginEndpoint,
          data);
      return response;
    } catch (e) {
      throw ('failed to load login api');

    }

  }
  Future<dynamic> registerApi(dynamic data) async {

    try{
      dynamic response = await _apiServices.getPostApiResponse(AppUrl.registeredApiEndpoints,
          data);
      return response;
    } catch (e) {
      throw ('failed to load register api');

    }

  }

}