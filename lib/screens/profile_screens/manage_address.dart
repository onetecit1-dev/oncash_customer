import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/components/common_loader.dart';
import 'package:oncash_customer/components/common_text.dart';
import 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart';
import 'package:oncash_customer/utils/colors.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class ManageAddress extends StatelessWidget {
  const ManageAddress({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ProfileController.to;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAddress();
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppBar(
        title: "Manage Address",
        leadingIcon: const Icon(Icons.chevron_left),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                Get.to(
                  () => AddAddressScreen(
                    name: controller.userName.value,
                    phoneNumber: controller.phoneNumber.value,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                minimumSize: const Size(double.infinity, 56),
                shape: const StadiumBorder(),
              ),
              child: Text(
                '+ ADD ADDRESS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value == true) {
                  return const Center(child: CommonLoader());
                }
                if (controller.addressResponseModel.value.data?.isEmpty ??
                    true) {
                  return const Center(
                    child: Text(
                      'No addresses added yet',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: controller.addressResponseModel.value.data?.length,
                  itemBuilder: (context, index) {
                    final data =
                        controller.addressResponseModel.value.data?[index];
                    return GestureDetector(
                      onTap: () {
                        controller.selectedAddressIndex.value = index;
                        controller.makeAddressAsDefault(data?.id ?? '');
                      },
                      child: Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    controller.selectedAddressIndex.value == index
                                    ? AppColors.primaryColor
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Radio<int>(
                                  value: index,
                                  groupValue: controller.selectedAddressIndex.value,
                                  onChanged: (_) {
                                    controller.selectedAddressIndex.value = index;
                                    controller.makeAddressAsDefault(data?.id ?? '');
                                  },
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CommonText(
                                        data?.name ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      CommonText(
                                        data?.addressType ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      CommonText(
                                        data?.address ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      CommonText(
                                        "+91 ${data?.mobileNo}" ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                      data?.alternateMobNo == ""
                                          ? SizedBox.shrink()
                                          : CommonText(
                                              "+91 ${data?.alternateMobNo}" ?? '',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14,
                                              ),
                                            ),
                                      const SizedBox(height: 4),

                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child:
                            SizedBox(
                              height: 30,
                              width: 60,
                              child: OutlinedButton.icon(

                                onPressed: () {
                                  Get.to(
                                        () => AddAddressScreen(
                                      name: controller.userName.value,
                                      phoneNumber: controller.phoneNumber.value,
                                      address: data?.address ?? '',
                                      state: data?.state ?? '',
                                      pincode: data?.pincode ?? '',
                                      alternateMobileNo: data?.alternateMobNo ?? '',
                                      landmark: data?.landmark ?? '',
                                      addressType: data?.addressType ?? '',
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.edit_outlined,           // slightly softer icon look
                                  size: 14,
                                  color: AppColors.whiteColor,
                                ),
                                label: Text(
                                  "Edit",
                                  style: TextStyle(
                                    fontSize: 12,                  // smaller & cleaner text
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.whiteColor,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  // ── Main styling ────────────────────────────────
                                  foregroundColor: AppColors.primaryColor,
                                  side: BorderSide(
                                    color: AppColors.primaryColor,
                                    width: 1.4,                    // slightly bolder border
                                  ),
                                  backgroundColor: AppColors.primaryColor, // very light tint
                                  padding: EdgeInsets.zero,
                                  // smaller height
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10), // your requested radius
                                  ),

                                  // ── Visual feedback ─────────────────────────────
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  iconAlignment: IconAlignment.end
                                ),

                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class AddAddressScreen extends StatefulWidget {
  final String name;
  final String phoneNumber;
  final String? address;
  final String? state;
  final String? pincode;
  final String? landmark;
  final String? alternateMobileNo;
  final String? addressType;
  const AddAddressScreen({
    super.key,
    required this.name,
    required this.phoneNumber,
    this.address,
    this.state,
    this.pincode,
    this.landmark,
    this.alternateMobileNo,
    this.addressType,
  });

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final profileController = ProfileController.to;

  // Controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final alternatePhoneController = TextEditingController();
  final landmarkController = TextEditingController();
  final addressController = TextEditingController();
  final pincodeController = TextEditingController();
  final stateController = TextEditingController();

  String? selectedAddressType;
  final addressTypes = ['HOME', 'WORK', 'OTHERS'];

  bool isFetchingLocation = false;
  bool isLoading = false;

  // Error flags
  bool nameError = false;
  bool phoneError = false;
  bool addressError = false;
  bool pincodeError = false;
  bool stateError = false;
  bool typeError = false;

  @override
  void initState() {
    // TODO: implement initState
    nameController.text = widget.name;
    phoneController.text = widget.phoneNumber;
    alternatePhoneController.text = widget.alternateMobileNo ?? '';
    landmarkController.text = widget.landmark ?? '';
    addressController.text = widget.address ?? '';
    stateController.text = widget.state ?? '';
    pincodeController.text = widget.pincode ?? '';
    final incomingType = widget.addressType?.trim().toUpperCase() ?? '';
    if (addressTypes.contains(incomingType)) {
      selectedAddressType = incomingType;
    } else {
      selectedAddressType = null;
    }
    super.initState();
  }

  Future<void> fetchCurrentLocation() async {
    setState(() => isFetchingLocation = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar("Location", "Please enable location services");
      setState(() => isFetchingLocation = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar("Permission", "Location permission denied");
        setState(() => isFetchingLocation = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar("Permission", "Location permission permanently denied");
      setState(() => isFetchingLocation = false);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        setState(() {
          addressController.text = [
            place.street,
            place.subLocality,
            place.locality,
            place.administrativeArea,
            place.subAdministrativeArea,
          ].where((e) => e?.isNotEmpty ?? false).join(", ");

          stateController.text = place.administrativeArea ?? '';
          pincodeController.text = place.postalCode ?? '';
        });
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to get location: $e");
    }

    setState(() => isFetchingLocation = false);
  }

  bool _validateForm() {
    setState(() {
      nameError = nameController.text.trim().isEmpty;
      phoneError =
          phoneController.text.trim().isEmpty ||
          phoneController.text.trim().length < 10;
      addressError = addressController.text.trim().isEmpty;
      pincodeError =
          pincodeController.text.trim().isEmpty ||
          pincodeController.text.trim().length != 6;
      stateError = stateController.text.trim().isEmpty;
      typeError = selectedAddressType == null;
    });

    return !(nameError ||
        phoneError ||
        addressError ||
        pincodeError ||
        stateError ||
        typeError);
  }

  Future<void> _saveAddress() async {
    if (!_validateForm()) {
      Get.snackbar("Validation", "Please fill all required fields correctly");
      return;
    }

    setState(() => isLoading = true);

    await profileController.addNewAddress(
      name: nameController.text.trim(),
      mobileNo: phoneController.text.trim(),
      alternateMobNo: alternatePhoneController.text.trim().isEmpty
          ? null
          : alternatePhoneController.text.trim(),
      landmark: landmarkController.text.trim().isEmpty
          ? null
          : landmarkController.text.trim(),
      addressType: selectedAddressType!,
      state: stateController.text.trim(),
      pincode: pincodeController.text.trim(),
      address: addressController.text.trim(),
    );

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: "Add New Address",
        centerTitle: true,
        leadingIcon: const Icon(Icons.chevron_left),
      ),
      body: Obx(
        () => profileController.isLoading.value || isLoading
            ? const Center(child: CommonLoader())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildField(
                      controller: nameController,
                      label: "Full Name",
                      required: false,
                      error: false,
                    ),
                    const SizedBox(height: 16),

                    _buildField(
                      controller: phoneController,
                      label: "Mobile Number",
                      keyboard: TextInputType.phone,
                      required: true,
                      error: phoneError,
                      maxLength: 10,
                    ),
                    const SizedBox(height: 16),

                    _buildField(
                      controller: alternatePhoneController,
                      label: "Alternate Mobile (optional)",
                      keyboard: TextInputType.phone,
                      maxLength: 10,
                    ),
                    const SizedBox(height: 16),

                    _buildField(
                      controller: landmarkController,
                      label: "Landmark (optional)",
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: selectedAddressType,
                      hint: const Text("Select Address Type"),
                      items: addressTypes
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedAddressType = value);
                      },
                      decoration: InputDecoration(
                        label: const Text.rich(
                          TextSpan(
                            text: "Address Type",
                            children: [
                              TextSpan(
                                text: " *",
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                        errorText: typeError ? "Required" : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildField(
                      controller: addressController,
                      label: "Full Address",
                      maxLines: 3,
                      required: true,
                      error: addressError,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildField(
                            controller: stateController,
                            label: "State",
                            required: true,
                            error: stateError,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildField(
                            controller: pincodeController,
                            label: "Pincode",
                            keyboard: TextInputType.number,
                            required: true,
                            error: pincodeError,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: isFetchingLocation
                            ? null
                            : fetchCurrentLocation,
                        icon: const Icon(Icons.my_location),
                        label: Text(
                          isFetchingLocation
                              ? "Fetching..."
                              : "Use Current Location",
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _saveAddress,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          "SAVE ADDRESS",
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    bool required = false,
    bool error = false,
    TextInputType keyboard = TextInputType.text,
    int? maxLines = 1,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        label: RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(color: Colors.black87),
            children: required
                ? const [
                    TextSpan(
                      text: " *",
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : null,
          ),
        ),
        errorText: error ? "Required field" : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        counterText: "",
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    alternatePhoneController.dispose();
    landmarkController.dispose();
    addressController.dispose();
    pincodeController.dispose();
    stateController.dispose();
    super.dispose();
  }
}
