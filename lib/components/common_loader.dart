import 'package:oncash_customer/utils/common_import.dart';

class CommonLoader extends StatelessWidget {
  const CommonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        strokeWidth: 7.0,
        color: AppColors.primaryColor,
        backgroundColor: AppColors.textGrey.withAlpha(80),
        strokeCap: StrokeCap.butt,
      ),
    );
  }
}
