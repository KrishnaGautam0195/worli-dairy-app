import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../utils/text_styles.dart';
import '../widgets/app_bottom_sheet.dart';
import '../widgets/base_text.dart';

class InternetService extends GetxService {
  final Connectivity _connectivity = Connectivity();

  final isConnected = true.obs;
  final isBottomSheetOpen = false.obs;

  @override
  void onInit() {
    super.onInit();

    ever(isConnected, (callback) => (!isConnected.value) ? openBottomSheet() : null);
    ever(isBottomSheetOpen, (callback) => (!isBottomSheetOpen.value) ? Get.back() : null);
    _connectivity.onConnectivityChanged.listen((result) {

      bool hasInternet =
      !result.contains(ConnectivityResult.none);

      isConnected.value = hasInternet;
      if(isConnected.value){
        isBottomSheetOpen.value = false;
      }
    });
  }


  void openBottomSheet(){
    isBottomSheetOpen.value = true;
    AppBottomSheet.show(isDismissible: false,enableDrag: false,child: noInternetBottomSheet(),backgroundColor: AppColors.cardBackground,margin: EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(20),padding: EdgeInsets.all(16));
  }

  Widget noInternetBottomSheet(){
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: 10,
          children: [
            Icon(Icons.signal_wifi_connected_no_internet_4_rounded),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(value: "No Internet Connection",style: mediumTextStyle(fontSize: 14),),
                  BaseText(value: "Check your network connection",style: regularTextStyle(fontSize: 12),),
                ],
              ),
            ),
            InkWell(splashFactory: NoSplash.splashFactory,onTap: () => isBottomSheetOpen.value = false,child: Icon(Icons.close),),
          ],
        ),
      ],
    );
  }

              // Positioned(
              //     bottom: 0,
              //     left: 0,
              //     right: 0,
              //     child: Material(
              //       color: Colors.transparent,
              //       child: Container(
              //         margin: EdgeInsets.only(bottom: 20,left: 20,right: 20),
              //         padding: EdgeInsets.symmetric(horizontal: 10,vertical: 8),
              //         decoration: BoxDecoration(
              //           borderRadius: BorderRadius.circular(12),
              //           color: Colors.white,
              //           boxShadow: [
              //             BoxShadow(
              //               color: AppColors.black.withOpacity(0.3),
              //               blurRadius: 10,
              //               spreadRadius: 1,
              //               offset: Offset(0, 10)
              //             ),
              //           ]
              //         ),
              //         child:
              //       ),
              //     )
              // )



}