import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/features/splash/controllers/splash_controller.dart';
import 'package:sixvalley_vendor_app/main.dart';

class NetworkInfo {
  final Connectivity connectivity;
  NetworkInfo(this.connectivity);

  Future<bool> get isConnected async {
    List<ConnectivityResult> result = await connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.wifi)  || result.contains(ConnectivityResult.mobile);
  }

  static void checkConnectivity(BuildContext context) {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      final ctx = Get.context;
      if (ctx == null) return;
      if(Provider.of<SplashController>(ctx, listen: false).firstTimeConnectionCheck) {
        Provider.of<SplashController>(ctx, listen: false).setFirstTimeConnectionCheck(false);
      }else {
        bool isConnected = result.contains(ConnectivityResult.wifi)  || result.contains(ConnectivityResult.mobile);
        if (isConnected) {
          ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
        }
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          backgroundColor: !isConnected ? Colors.red : Colors.green,
          duration: Duration(seconds: !isConnected ? 3 : 3),
          content: Text(
            !isConnected ? getTranslated('no_connection', ctx) ?? 'No connection' : getTranslated('connected', ctx) ?? 'Connected',
            textAlign: TextAlign.center,
          ),
        ));
      }
    });
  }
}
