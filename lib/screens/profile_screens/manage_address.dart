import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oncash_customer/utils/common_import.dart';
import 'package:http/http.dart' as http;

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
                    name:
                        controller.profileResponseModel.value.data?.name ?? '',
                    phoneNumber:
                        controller.profileResponseModel.value.data?.phone ?? '',
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                minimumSize: const Size(double.infinity, 56),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                '+ Add Address',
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
                if (controller.isLoading.value) {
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
                final addresses =
                    controller.addressResponseModel.value.data ?? [];
                return RadioGroup<int>(
                  groupValue: controller.selectedAddressIndex.value,
                  onChanged: (i) {
                    if (i == null || i >= addresses.length) return;
                    controller.selectedAddressIndex.value = i;
                    controller.makeAddressAsDefault(addresses[i].id ?? '');
                  },
                  child: ListView.builder(
                    itemCount: addresses.length,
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
                                      controller.selectedAddressIndex.value ==
                                          index
                                      ? AppColors.primaryColor
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Radio<int>(value: index),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                          "+91 ${data?.mobileNo ?? ''}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            color: AppColors.primaryColor,
                                          ),
                                        ),
                                        if (data?.alternateMobNo != null &&
                                            data!.alternateMobNo!.isNotEmpty)
                                          CommonText(
                                            "+91 ${data.alternateMobNo}",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: SizedBox(
                                height: 30,
                                width: 60,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Get.to(
                                      () => AddAddressScreen(
                                        isEdit: true,
                                        name: data?.name ?? '',
                                        phoneNumber: data?.mobileNo ?? '',
                                        address: data?.address ?? '',
                                        state: data?.state ?? '',
                                        pincode: data?.pincode ?? '',
                                        alternateMobileNo:
                                            data?.alternateMobNo ?? '',
                                        landmark: data?.landmark ?? '',
                                        addressType: data?.addressType ?? '',
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                    color: AppColors.whiteColor,
                                  ),
                                  label: const Text(
                                    "Edit",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryColor,
                                    side: const BorderSide(
                                      color: AppColors.primaryColor,
                                      width: 1.4,
                                    ),
                                    backgroundColor: AppColors.primaryColor,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 0,
                                    shadowColor: Colors.transparent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== ADD ADDRESS SCREEN ====================

class AddAddressScreen extends StatefulWidget {
  final String name;
  final String phoneNumber;
  final String? address;
  final String? state;
  final String? pincode;
  final String? landmark;
  final String? alternateMobileNo;
  final String? addressType;

  /// True when editing an existing address (the server keeps one address per
  /// type, so saving replaces the address of that type).
  final bool isEdit;

  const AddAddressScreen({
    super.key,
    this.isEdit = false,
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
  bool localLoading = false;

  // Error flags
  bool nameError = false;
  bool phoneError = false;
  bool addressError = false;
  bool pincodeError = false;
  bool stateError = false;
  bool typeError = false;

  final List<String> indianStates = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Andaman and Nicobar Islands',
    'Chandigarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Jammu and Kashmir',
    'Ladakh',
    'Lakshadweep',
    'Puducherry',
  ];

  @override
  void initState() {
    // Prefer the values passed in (the address being edited, or the
    // profile for a new one); fall back to what's stored at login.
    nameController.text = widget.name.trim().isNotEmpty
        ? widget.name.trim()
        : (SessionStorage.name ?? '');
    phoneController.text = widget.phoneNumber.trim().isNotEmpty
        ? widget.phoneNumber.trim()
        : (SessionStorage.phone ?? '');
    alternatePhoneController.text = widget.alternateMobileNo ?? '';
    landmarkController.text = widget.landmark ?? '';
    addressController.text = widget.address ?? '';
    stateController.text = widget.state ?? '';
    pincodeController.text = widget.pincode ?? '';

    final incomingType = widget.addressType?.trim().toUpperCase() ?? '';
    if (addressTypes.contains(incomingType)) {
      selectedAddressType = incomingType;
    }

    super.initState();
  }

  Future<void> fetchCurrentLocation() async {
    setState(() => isFetchingLocation = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar("Location Off", "Please turn on location services.");
      setState(() => isFetchingLocation = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar("Permission Needed", "Location permission was denied.");
        setState(() => isFetchingLocation = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        "Permission Needed",
        "Location permission is blocked. Please allow it in Settings.",
      );
      setState(() => isFetchingLocation = false);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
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
      Get.snackbar("Error", "Failed to fetch location");
    }

    setState(() => isFetchingLocation = false);
  }

  Future<bool> _validatePincode(String pincode) async {
    setState(() => localLoading = true);
    try {
      final response = await http.get(
        Uri.parse('https://www.oncash.in/ajax/filter_location.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true && data['records'] != null) {
          final records = data['records'] as List;
          final exists = records.any(
            (record) => record['pincode']?.toString().trim() == pincode.trim(),
          );
          return exists;
        }
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      setState(() => localLoading = false);
    }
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
      Get.snackbar(
        "Check Your Details",
        "Please fill in all required fields correctly.",
      );
      return;
    }

    final pincode = pincodeController.text.trim();
    final isValidPincode = await _validatePincode(pincode);

    if (!isValidPincode) {
      setState(() => pincodeError = true);
      // Snackbar removed as requested
      return;
    }

    // The server keeps one address per type: adding a new address with a
    // type that's already used replaces the old one. Ask first.
    final type = selectedAddressType!.toUpperCase();
    final existing = (profileController.addressResponseModel.value.data ?? [])
        .where((a) => (a.addressType ?? '').toUpperCase() == type)
        .firstOrNull;
    if (!widget.isEdit && existing != null) {
      final replace = await Get.dialog<bool>(
        AlertDialog(
          title: const Text("Replace Address?"),
          content: Text(
            "You already have an address saved as $type (${existing.address ?? ''}). "
            "Saving will replace it. Choose another address type to keep both.",
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text("Replace"),
            ),
          ],
        ),
      );
      if (replace != true) return;
    }

    setState(() => localLoading = true);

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
      pincode: pincode,
      address: addressController.text.trim(),
    );

    setState(() => localLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: widget.isEdit ? "Edit Address" : "Add New Address",
        centerTitle: true,
        leadingIcon: const Icon(Icons.chevron_left),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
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
                  initialValue: selectedAddressType,
                  hint: const Text("Select Address Type"),
                  items: addressTypes
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => selectedAddressType = value),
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
                      child: Autocomplete<String>(
                        initialValue: TextEditingValue(
                          text: stateController.text,
                        ),
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<String>.empty();
                          }
                          final query = textEditingValue.text
                              .toLowerCase()
                              .trim();
                          return indianStates
                              .where(
                                (state) => state.toLowerCase().contains(query),
                              )
                              .toList()
                            ..sort((a, b) {
                              final aLower = a.toLowerCase();
                              final bLower = b.toLowerCase();
                              final aStarts = aLower.startsWith(query);
                              final bStarts = bLower.startsWith(query);
                              if (aStarts && !bStarts) return -1;
                              if (!aStarts && bStarts) return 1;
                              return a.compareTo(b);
                            });
                        },
                        onSelected: (String selection) {
                          stateController.text = selection;
                          setState(() {});
                        },
                        fieldViewBuilder:
                            (
                              context,
                              textEditingController,
                              focusNode,
                              onFieldSubmitted,
                            ) {
                              textEditingController.text = stateController.text;
                              return TextField(
                                controller: textEditingController,
                                focusNode: focusNode,
                                decoration: InputDecoration(
                                  label: const Text.rich(
                                    TextSpan(
                                      text: "State",
                                      children: [
                                        TextSpan(
                                          text: " *",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ],
                                    ),
                                  ),
                                  errorText: stateError ? "Required" : null,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  suffixIcon: const Icon(Icons.arrow_drop_down),
                                ),
                                onChanged: (value) =>
                                    stateController.text = value,
                              );
                            },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildField(
                        controller: pincodeController,
                        label: "Pincode",
                        keyboard: TextInputType.number,
                        required: false, // ← Removed required *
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
                    onPressed: isFetchingLocation ? null : fetchCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: Text(
                      isFetchingLocation
                          ? "Fetching..."
                          : "Use Current Location",
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: AppColors.whiteColor,
                      disabledForegroundColor: AppColors.whiteColor,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: localLoading ? null : _saveAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      shape: const StadiumBorder(),
                    ),
                    child: localLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            "Save Address",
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
          if (localLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(child: CommonLoader()),
            ),
        ],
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
        errorText: error
            ? (label == "Pincode"
                  ? "Service not available in this area"
                  : "Required field")
            : null,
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
