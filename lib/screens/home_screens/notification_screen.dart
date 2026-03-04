

import '../../utils/common_import.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    return Obx(
          () => RefreshIndicator(
        onRefresh: ()async {
          HomeController.to.getNotificationList();
        },
        child: Scaffold(
          backgroundColor: AppColors.screenBg,
          appBar: CommonAppBar(
            leadingIcon: Icon(Icons.chevron_left, color: AppColors.blackColor),
            title: "Notification",
          ),
          body: HomeController.to.isLoading.value == true
              ? CommonLoader(

          )
              : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  SizedBox(height: screenHeight * 0.02),
                  showList(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget showList(BuildContext context) {
    final controller = HomeController.to;
    final notification = controller.notification.data;

    if(notification?.length ==0 || notification == null){
      return Center(child: CommonText("No Data"));
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: notification?.length ?? 0,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final data = notification?[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: data?.status == "unread"
                ? AppColors.primaryColor.withOpacity(0.08)
                : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.greyColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Icon / Dot
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: data?.status == "unread"
                      ? AppColors.primaryColor
                      : Colors.transparent,
                ),
              ),
              const SizedBox(width: 12),

              // Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data?.msgHeader ?? "",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blackColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data?.msgBody ?? "",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data?.createdAt ?? "",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
