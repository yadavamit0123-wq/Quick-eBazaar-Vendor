import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/features/chat/screens/inbox_screen.dart';
import 'package:sixvalley_vendor_app/features/maintenance/maintenance_screen.dart';
import 'package:sixvalley_vendor_app/features/notification/screens/notification_screen.dart';
import 'package:sixvalley_vendor_app/features/order_details/screens/order_details_screen.dart';
import 'package:sixvalley_vendor_app/features/product/screens/product_list_screen.dart';
import 'package:sixvalley_vendor_app/features/refund/domain/models/refund_model.dart';
import 'package:sixvalley_vendor_app/features/refund/screens/refund_details_screen.dart';
import 'package:sixvalley_vendor_app/features/splash/domain/models/config_model.dart';
import 'package:sixvalley_vendor_app/features/update/screen/update_screen.dart';
import 'package:sixvalley_vendor_app/features/wallet/screens/wallet_screen.dart';
import 'package:sixvalley_vendor_app/helper/network_info.dart';
import 'package:sixvalley_vendor_app/features/auth/controllers/auth_controller.dart';
import 'package:sixvalley_vendor_app/features/splash/controllers/splash_controller.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/notification/models/notification_body.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/features/auth/screens/auth_screen.dart';
import 'package:sixvalley_vendor_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:sixvalley_vendor_app/features/splash/widgets/splash_painter_widget.dart';

class SplashScreen extends StatefulWidget {
  final NotificationBody? body;
  const SplashScreen({super.key, this.body});
  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      initVendorLatePlugins();
      Provider.of<AuthController>(context, listen: false).setUnAuthorize(false, update: false);
      initCall();
    });
  }

  BuildContext? get _navContext => Get.context ?? (mounted ? context : null);

  void _goToAuth() {
    final ctx = _navContext;
    if (ctx == null) return;
    final auth = Provider.of<AuthController>(ctx, listen: false);
    if (auth.isLoggedIn()) {
      Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } else {
      Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
    }
  }

  Future<void> initCall() async {
    NetworkInfo.checkConnectivity(context);
    try {
      final isSuccess = await Provider.of<SplashController>(context, listen: false).initConfig();
      if (!mounted) return;
      if (!isSuccess) {
        _goToAuth();
        return;
      }
      final splash = Provider.of<SplashController>(context, listen: false);
      splash.getBusinessPagesList('default');
      splash.initShippingTypeList(context, '');
      Timer(const Duration(seconds: 1), () async {
        if (!mounted) return;
        try {
          final ctx = _navContext;
          if (ctx == null) return;
          final splashNow = Provider.of<SplashController>(ctx, listen: false);
          final config = splashNow.configModel;
          final SellerAppVersionControl? appVersion = config?.sellerAppVersionControl;
          String minimumVersion = '0';

          if (Platform.isAndroid) {
            minimumVersion = appVersion?.forAndroid?.version ?? '0';
          } else if (Platform.isIOS) {
            minimumVersion = appVersion?.forIos?.version ?? '0';
          }
          if (minimumVersion.isEmpty) {
            minimumVersion = '0';
          }

          if (compareVersions(minimumVersion, AppConstants.appVersion) == 1) {
            Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const UpdateScreen()));
          } else if (config?.maintenanceModeData?.maintenanceStatus == 1 &&
              config?.maintenanceModeData?.selectedMaintenanceSystem?.vendorApp == 1) {
            Navigator.of(ctx).pushReplacement(MaterialPageRoute(
              builder: (_) => const MaintenanceScreen(),
              settings: const RouteSettings(name: 'MaintenanceScreen'),
            ));
          } else if (widget.body != null) {
            final String notificationType = widget.body?.type ?? '';
            switch (notificationType.toLowerCase()) {
              case 'chatting':
                Navigator.of(ctx).pushReplacement(MaterialPageRoute(
                    builder: (_) => InboxScreen(
                        fromNotification: true,
                        initIndex: widget.body?.messageKey == 'message_from_delivery_man' ? 1 : 0)));
                break;
              case 'theme':
                Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const NotificationScreen()));
                break;
              case 'order':
                Navigator.of(ctx).pushReplacement(MaterialPageRoute(
                    builder: (_) => OrderDetailsScreen(
                        orderId: int.tryParse(widget.body?.orderId?.toString() ?? '') ?? 0,
                        fromNotification: true)));
                break;
              case 'wallet':
              case 'wallet_withdraw':
                Navigator.of(ctx).pushReplacement(
                    MaterialPageRoute(builder: (_) => const WalletScreen(fromNotification: true)));
                break;
              case 'product_request_approved_message':
                Navigator.of(ctx).pushReplacement(
                    MaterialPageRoute(builder: (_) => const ProductListMenuScreen(fromNotification: true)));
                break;
              case 'refund':
                Navigator.of(ctx).pushReplacement(MaterialPageRoute(
                    builder: (_) => RefundDetailsScreen(
                        fromNotification: true,
                        refundModel: RefundModel(id: widget.body?.refundId),
                        orderDetailsId: widget.body?.orderDetailsId)));
                break;
              default:
                Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const NotificationScreen()));
            }
          } else {
            final auth = Provider.of<AuthController>(ctx, listen: false);
            if (auth.isLoggedIn()) {
              await auth.updateToken(ctx);
              if (!mounted) return;
              Navigator.of(_navContext ?? ctx)
                  .pushReplacement(MaterialPageRoute(builder: (_) => const DashboardScreen()));
            } else {
              Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
            }
          }
        } catch (e, st) {
          debugPrint('Vendor splash routing failed: $e\n$st');
          _goToAuth();
        }
      });
    } catch (e, st) {
      debugPrint('Vendor splash init failed: $e\n$st');
      _goToAuth();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        body: Stack(
          clipBehavior: Clip.none, children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: CustomPaint(
              painter: SplashPainterWidget(color: Theme.of(context).primaryColor),
            ),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Hero(
                    tag:'logo',
                    child: Image.asset(Images.whiteLogo, height: 80.0,
                        fit: BoxFit.cover, width: 80.0,
                        errorBuilder: (_, __, ___) => const SizedBox(height: 80, width: 80))),
                const SizedBox(height: Dimensions.paddingSizeExtraLarge,),
                Text(AppConstants.appName, style: titilliumBold.copyWith(fontSize: Dimensions.fontSizeWallet,
                    color: Colors.white),
                ),
              ],
            ),
          ),
        ],
        )
    );
  }

  int compareVersions(String version1, String version2) {
    List<String> v1Components = version1.split('.');
    List<String> v2Components = version2.split('.');

    int maxLength = v1Components.length > v2Components.length
        ? v1Components.length
        : v2Components.length;

    for (int i = 0; i < maxLength; i++) {
      int v1Part = i < v1Components.length ? int.tryParse(v1Components[i]) ?? 0 : 0;
      int v2Part = i < v2Components.length ? int.tryParse(v2Components[i]) ?? 0 : 0;

      if (v1Part > v2Part) return 1;
      if (v1Part < v2Part) return -1;
    }

    return 0;
  }


}
