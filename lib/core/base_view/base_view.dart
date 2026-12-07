import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'loading_widget.dart';

/// BaseView: Simplified and optimized
/// Handles:
/// - Transparent AppBar & status bar
/// - Global Scaffold setup
/// - Optional loading overlay
/// Extend this class and implement `body()`.
abstract class BaseView<Controller> extends GetView<Controller> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  BaseView({super.key});

  /// Build your page content here
  Widget body(BuildContext context);

  /// Optional: Show loading overlay
  bool isLoading() => false;

  /// Optional: Customize page background
  Color pageBackgroundColor() => Get.theme.scaffoldBackgroundColor;

  /// Optional: Override for transparent status bar color
  Color statusBarColor() => Colors.transparent;

  /// Optional: Customize status bar brightness
  Brightness statusBarBrightness() => Brightness.light;

  /// Optional: AppBar widget
  PreferredSizeWidget? appBar() => null;

  /// Optional: FloatingActionButton
  Widget? floatingActionButton() => null;

  /// Optional: BottomNavigationBar
  Widget? bottomNavigationBar(BuildContext context) => null;

  /// Optional: Drawer
  Widget? appDrawer() => null;

  /// Optional: Overlay widget
  Widget? overlayWidget() => null;

  /// Handle back button press
  Future<bool> onBackPressed() async => true;

  /// Handle extendBody
  bool extendBody() => false;

  /// Handle bool? resizeToAvoidBottomInset
  bool? resizeToAvoidBottomInset() => null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Stack(
        children: [
          _buildAnnotatedRegion(context),
          if (isLoading()) const LoadingWidget(),
        ],
      ),
    );
  }

  /// Wrap page with AnnotatedRegion for status bar styling
  Widget _buildAnnotatedRegion(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset(),
      backgroundColor: pageBackgroundColor(),
      appBar: appBar(),
      body: body(context),
      drawer: appDrawer(),
      bottomNavigationBar: bottomNavigationBar(context),
      floatingActionButton: floatingActionButton(),
      extendBody: extendBody(),
    );
  }
}
