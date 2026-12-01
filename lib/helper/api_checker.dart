import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/common/basewidgets/custom_snackbar_widget.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/features/auth/controllers/auth_controller.dart';
import 'package:sixvalley_vendor_app/features/auth/screens/auth_screen.dart';

class ApiChecker {
  static void checkApi(ApiResponse apiResponse,  {bool firebaseResponse = false}) {
    final ctx = Get.context;
    if (ctx == null) return;
    if(apiResponse.error.toString() == 'unauthorized') {
      Provider.of<AuthController>(ctx,listen: false).clearSharedData();

      if(Provider.of<AuthController>(ctx,listen: false).isUnAuthorize == false) {
        debugPrint("==401==>>Inside");
        try {
          Navigator.of(ctx).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const AuthScreen()), (route) => false);
        } catch( ex) {
          debugPrint("===RouteException==>>$ex");
        }
      }
      Provider.of<AuthController>(ctx,listen: false).setUnAuthorize(true, update: true);
    }else {
      String? errorMessage;
      if (apiResponse.error is String) {
        errorMessage = apiResponse.error.toString();
      } else {
        try {
          errorMessage = apiResponse.error.errors[0].message;
        } catch (_) {
          errorMessage = apiResponse.error.toString();
        }
      }
      if (kDebugMode) {
        print(errorMessage);
      }
      if(errorMessage != null && errorMessage.isNotEmpty){
        showCustomSnackBarWidget(firebaseResponse ? errorMessage.replaceAll('_', ' ') : errorMessage, ctx, sanckBarType: SnackBarType.error);
      }
    }
  }
}