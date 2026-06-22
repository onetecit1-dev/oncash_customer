import 'package:cached_network_image/cached_network_image.dart';
import 'package:octo_image/octo_image.dart';
import 'package:oncash_customer/utils/common_import.dart';


class CustomNetworkImage extends StatelessWidget {
  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0.0,
    this.placeholder,
    this.brokenImageWidget,
    this.loadingColor,
    this.backgroundColor = Colors.transparent,
    this.opacity = 1.0,
    this.tintColor,
    this.tintBlendMode = BlendMode.srcIn,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final Widget? placeholder;
  final Widget? brokenImageWidget;
  final Color? loadingColor;
  final Color backgroundColor;

  final double opacity;
  final Color? tintColor;
  final BlendMode tintBlendMode;

  @override
  Widget build(BuildContext context) {
    Widget image = OctoImage(
      image: CachedNetworkImageProvider(imageUrl),

      width: width,
      height: height,
      fit: fit,

      // Placeholder
      placeholderBuilder: placeholder != null
          ? (_) => placeholder!
          : OctoPlaceholder.circularProgressIndicator(),

      // Error Widget
      errorBuilder: (context, error, stackTrace) {
        return brokenImageWidget ??
            Container(
              color: Colors.grey.shade200,
              alignment: Alignment.center,
              child: const Icon(
                Icons.broken_image_outlined,
                size: 40,
                color: Colors.grey,
              ),
            );
      },

      fadeInDuration: const Duration(milliseconds: 300),
      fadeOutDuration: const Duration(milliseconds: 300),
    );

    // Apply Tint
    if (tintColor != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.mode(tintColor!, tintBlendMode),
        child: image,
      );
    }

    // Apply Opacity
    image = Opacity(
      opacity: opacity,
      child: image,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: backgroundColor,
        child: image,
      ),
    );
  }
}