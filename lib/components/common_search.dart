import 'package:oncash_customer/utils/common_import.dart';

class CommonSearchTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final EdgeInsets contentPadding;
  final Color borderColor;
  final bool isGradient;
  final Color searchIconColor;
  final bool enableNavigation;
  final bool showCursor;
  final bool autofocus;
  final Function(String)? onChanged;
  final Function()? onEditingComplete;


  const CommonSearchTextField({
    Key? key,
    this.controller,
    this.hintText = "Search your device here...",
    this.onChanged,
    this.onEditingComplete,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.isGradient = false,
    this.enableNavigation = false,
    this.searchIconColor = const Color(0XFF077F29),
    this.borderColor = const Color(0xFF67A056),  this.showCursor = false,  this.autofocus = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: isGradient
            ? const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFD0FFDA),
            Color(0xFF67A056),
          ],
        )
            : null,
        borderRadius: BorderRadius.circular(25.0),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: isGradient
            ? [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ]
            : [],
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        onChanged: onChanged,
        showCursor: showCursor,
        onEditingComplete:  onEditingComplete,
        onTap: enableNavigation ?
                () {
              /// default behavior
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 350),
                  pageBuilder: (_, __, ___) =>
                  const CommonSearchScreen(),
                  transitionsBuilder: (_, animation, __, child) {
                    final tween = Tween(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).chain(
                      CurveTween(curve: Curves.easeOutCubic),
                    );
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
                ),
              );
            } : null,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0XFF403838)),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: contentPadding,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(4.0),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: searchIconColor,
              child: CustomNetworkImage(
                imageUrl:
                "https://www.oncash.in/media/customer-app/search.png",
                height: 20,
                width: 20,
                fit: BoxFit.cover,
              ),
            ),
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

