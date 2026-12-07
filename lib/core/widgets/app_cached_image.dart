import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'app_shimmer.dart';

class AppCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double? borderRadius;
  final double? iconSize;
  final IconData? icon;
  final Widget? replaceIcon;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.icon,
    this.iconSize,
    this.replaceIcon,
  });

  Widget _image(CachedNetworkImageProvider provider) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: provider,
          fit: fit,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      imageBuilder: (context, imageProvider) =>
          _image(imageProvider as CachedNetworkImageProvider),

      placeholder: (context, url) => AppShimmer(
        height: height,
        width: width,
        borderRadius: borderRadius ?? 0,
      ),

      errorWidget: (context, url, error) => Container(
        height: height,
        width: width,
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: replaceIcon ?? Icon(icon ?? Icons.broken_image,size: iconSize,),
      ),
    );
    
    if(!imageUrl.contains("http")){
      imageWidget = Image.file(
        File(imageUrl), height: height,
        width: width, fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          width: width,
          color: Colors.grey.shade300,
          alignment: Alignment.center,
          child: replaceIcon ?? Icon(icon ?? Icons.broken_image,size: iconSize),
        ),
      );
    }

      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? 0),
        child: imageWidget,
      );

  }
}