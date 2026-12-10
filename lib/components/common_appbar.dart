import 'package:oncash_customer/utils/common_import.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leadingIcon;
  final VoidCallback? onLeadingPressed;
  final Color backgroundColor;
  final List<Color> gradientColors;
  final List<double>? gradientStops;
  final bool centerTitle;
  final List<Widget>? actions;
  final double height;
  final double borderRadius;

  const CommonAppBar({
    super.key,
    required this.title,
    this.leadingIcon,
    this.onLeadingPressed,
    this.backgroundColor = Colors.transparent,
    this.gradientColors = const [
      Color(0xFF093814),
      Color(0xFF0A4B1A),
      Color(0xFF0B521D),
      Color(0xFF0C581F),
      Color(0xFF0D5F22),
      Color(0xFF0E6A25),
      Color(0xFF0F7C2B),
      Color(0xFF11882F),
      Color(0xFF129E37),
      Color(0xFF13A239),
    ],
    this.gradientStops,
    this.centerTitle = true,
    this.actions,
    this.height = kToolbarHeight,
    this.borderRadius = 16.0,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    // Hide the back button on root screens (e.g. bottom-nav tabs) where there
    // is nothing to go back to, unless the screen supplies its own action.
    final bool canGoBack = ModalRoute.of(context)?.canPop ?? false;
    final bool showLeading =
        leadingIcon != null && (onLeadingPressed != null || canGoBack);

    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle.light,
      backgroundColor: backgroundColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: height,
      leading: showLeading
          ? Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: CircleAvatar(
                radius: 5,
                backgroundColor: AppColors.whiteColor,
                child: IconButton(
                  icon: leadingIcon!,
                  onPressed:
                      onLeadingPressed ?? () => Navigator.maybePop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            )
          : null,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      centerTitle: centerTitle,
      actions: actions,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
            stops: gradientStops,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(borderRadius),
            bottomRight: Radius.circular(borderRadius),
          ),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 4),
              blurRadius: 12,
              color: Colors.black.withValues(alpha: 0.1),
            ),
          ],
        ),
      ),
    );
  }
}
