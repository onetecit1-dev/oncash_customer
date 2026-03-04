import 'package:oncash_customer/utils/common_import.dart';
class CommonViewAllButton extends StatelessWidget {
  final VoidCallback onTap;
  const CommonViewAllButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    return   InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          color: AppColors.primaryColor,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 4.0),
          child: CommonText(
            "View All",
            style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: screenHeight * 0.015,
                fontWeight: FontWeight.w400,

            ),
          ),
        ),
      ),
    );
  }
}
