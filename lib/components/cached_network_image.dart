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

  // New parameters
  final double opacity;
  final Color? tintColor;
  final BlendMode tintBlendMode;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: backgroundColor,
        child: Image.network(
          imageUrl,
          fit: fit,

          // ✅ Loading state
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              Widget loadedImage = child;

              // Tint support
              if (tintColor != null) {
                loadedImage = ColorFiltered(
                  colorFilter: ColorFilter.mode(tintColor!, tintBlendMode),
                  child: loadedImage,
                );
              }

              // Opacity support
              loadedImage = Opacity(
                opacity: opacity,
                child: loadedImage,
              );

              return AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 300),
                child: loadedImage,
              );
            }

            return placeholder ??
                Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                        : null,
                    strokeWidth: 2.5,
                    color: loadingColor ?? Theme.of(context).primaryColor,
                  ),
                );
          },

          // ✅ Error state (BROKEN IMAGE HANDLER)
          errorBuilder: (context, error, stackTrace) {
            return brokenImageWidget ??
                Container(
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                );
          },
        ),
      ),
    );
  }
}