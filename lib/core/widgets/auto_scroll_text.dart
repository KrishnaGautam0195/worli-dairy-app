import 'dart:async';
import 'package:flutter/material.dart';

class AutoScrollText extends StatefulWidget {
  final Widget child;
  final int? milliseconds;

  const AutoScrollText({super.key, required this.child, this.milliseconds});

  @override
  State<AutoScrollText> createState() => _AutoScrollTextState();
}

class _AutoScrollTextState extends State<AutoScrollText> {
  final ScrollController _controller = ScrollController();
  Timer? _timer;
  bool forward = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      startAutoScroll();
    });
  }

  void startAutoScroll() {
    _timer = Timer.periodic(Duration(milliseconds: widget.milliseconds ?? 100), (_) {
      if (!_controller.hasClients) return;

      double max = _controller.position.maxScrollExtent;
      double min = _controller.position.minScrollExtent;

      double offset = _controller.offset + (forward ? 1 : -1);

      if (offset >= max) {
        forward = false;
      } else if (offset <= min) {
        forward = true;
      }

      _controller.jumpTo(offset.clamp(min, max));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: widget.child,
    );
  }
}