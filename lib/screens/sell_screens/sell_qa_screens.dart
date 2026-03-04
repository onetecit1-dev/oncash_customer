import 'package:flutter/cupertino.dart';
import 'package:oncash_customer/model/attributes_response_model.dart';
import 'package:oncash_customer/model/qa_resposne_model.dart';
import 'package:oncash_customer/utils/common_import.dart';

class SellQAScreen extends StatefulWidget {
  const SellQAScreen({super.key});

  @override
  State<SellQAScreen> createState() => _SellQAScreenState();
}

class _SellQAScreenState extends State<SellQAScreen> {
  List<String?> selectedAnswers = List.filled(4, null);
  List<String> yesAnswersId = [];
  late PageController _pageController;
  int _currentPage = 0;
  double _progressValue = 0.25;
  bool _submitted = false;

  // QA cache
  List<QaData> qaQuestions = [];

  // Answers
  final Map<String, String> qaAnswers = {};
  final Map<String, Map<String, dynamic>> fieldAnswers = {
    "2": {},
    "3": {},
    "4": {},
    "5": {},
  };

  // Selections
  final Map<String, String?> selectedSingleOptions = {};
  final Map<String, Set<String>> selectedMultiOptions = {};

  // Track which attribute questions are "revealed"
  final Map<int, Set<int>> _revealedAttributes = {
    1: {0},
    2: {0},
    3: {0},
    4: {0},
  };

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onAnswerSelected(int index, String answer, int id) {
    setState(() {
      final String? previousAnswer = selectedAnswers[index];
      selectedAnswers[index] = answer;

      final String questionIdStr = id.toString();
      qaAnswers[questionIdStr] = answer.toLowerCase();

      if (answer == 'Yes') {
        if (previousAnswer != 'Yes') {
          yesAnswersId.add(questionIdStr);
        }
      } else {
        yesAnswersId.remove(questionIdStr);
      }

      // ───────────────────────────────
      // Question 1 = No → immediate submit (your required behavior)
      // ───────────────────────────────
      if (index == 0 && answer == 'No') {
        selectedAnswers.fillRange(1, selectedAnswers.length, null);
        qaAnswers.clear();
        qaAnswers[questionIdStr] = 'no';
        yesAnswersId.clear();

        SellGadgetsController.to.submitEvaluation(qaAnswers, {});
        return; // stop here — no navigation
      }

      // ───────────────────────────────────────────────────────────────
      // For questions 2,3,4 → any "No" should trigger attribute navigation
      // ───────────────────────────────────────────────────────────────
      if (index >= 1 && answer == 'No') {
        // Auto-navigate to the first relevant attribute page (or submit if none)
        _navigateToAttributes();
        return;
      }

      // ───────────────────────────────────────────────────────────────
      // All questions answered → only proceed if we haven't already navigated
      // (this mainly catches the all-Yes case)
      // ───────────────────────────────────────────────────────────────
      final bool allAnswered = selectedAnswers.every((e) => e != null);

      if (allAnswered) {
        // If we reach here → either all Yes, or some No but didn't trigger auto-nav yet
        // (the No cases for 2-4 should have already navigated above)
        _navigateToAttributes();
      }

      // If not all answered yet → just update UI (Next button will appear only when appropriate)
    });
  }

  Future<void> _navigateToAttributes() async {
    // Reset selections and revealed attributes for fresh start
    setState(() {
      selectedSingleOptions.clear();
      selectedMultiOptions.clear();
      for (var key in fieldAnswers.keys) {
        fieldAnswers[key]!.clear();
      }
      _revealedAttributes.clear();
      _revealedAttributes.addAll({
        1: {0},
        2: {0},
        3: {0},
        4: {0},
      });
      _submitted = false;
    });

    // Fetch attributes based on current Yes answers
    await SellGadgetsController.to.getAttributes(yesAnswersId);

    if (!mounted) return;

    final c = SellGadgetsController.to;

    // Find the first page that has attributes
    int targetPage = 1;

    // We **do NOT** skip to submit if earlier groups are empty
    // We only submit if **ALL** relevant groups are empty

    bool hasAnyAttributes = false;

    if (!(c.groupTwoAttributeData.value.data?.isEmpty ?? true)) {
      hasAnyAttributes = true;
    } else if (!(c.groupThreeAttributeData.value.data?.isEmpty ?? true)) {
      targetPage = 2;
      hasAnyAttributes = true;
    } else if (!(c.groupFourAttributeData.value.data?.isEmpty ?? true)) {
      targetPage = 3;
      hasAnyAttributes = true;
    } else if (!(c.groupFiveAttributeData.value.data?.isEmpty ?? true)) {
      targetPage = 4;
      hasAnyAttributes = true;
    }

    if (!hasAnyAttributes) {
      // Really no attributes at all → now we submit
      SellGadgetsController.to.submitEvaluation(qaAnswers, fieldAnswers);
      return;
    }

    // There is at least one group with attributes → animate to it
    _pageController.animateToPage(
      targetPage,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    setState(() {
      _currentPage = targetPage;
      _progressValue = 0.25 + (targetPage * 0.15);
      if (targetPage == 4) _progressValue = 0.85;
    });
  }

  void _navigateToNextAttributePage() {
    final c = SellGadgetsController.to;
    int targetPage = _currentPage + 1;

    while (targetPage <= 4) {
      final bool isEmpty = switch (targetPage) {
        1 => (c.groupTwoAttributeData.value.data?.isEmpty ?? true),
        2 => (c.groupThreeAttributeData.value.data?.isEmpty ?? true),
        3 => (c.groupFourAttributeData.value.data?.isEmpty ?? true),
        4 => (c.groupFiveAttributeData.value.data?.isEmpty ?? true),
        _ => true,
      };
      if (!isEmpty) break;
      targetPage++;
    }

    if (targetPage > 4) {
      if (!_submitted) {
        _submitted = true;
        SellGadgetsController.to.submitEvaluation(qaAnswers, fieldAnswers);
      }
      return;
    }

    _pageController.animateToPage(
      targetPage,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    setState(() {
      _currentPage = targetPage;
      _progressValue = 0.25 + (targetPage * 0.15);
      if (targetPage == 4) _progressValue = 0.85;
    });
  }

  Widget _buildBottomNavigation() {
    if (_currentPage == 0) {
      final bool allAnswered = selectedAnswers.every((answer) => answer != null);
      if (!allAnswered) {
        return const SizedBox.shrink();
      }

      // Only show Next button when ALL are Yes
      // (because any No on 2,3,4 already triggered auto navigation)
      final bool allYes = selectedAnswers.every((e) => e == 'Yes');

      if (!allYes) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.all(12),
        child: CommonButton(
          onPressed: _navigateToAttributes,
          text: "Next",
          color: AppColors.primaryColor,
          foregroundColor: AppColors.whiteColor,
        ),
      );
    }

    // Attribute pages (1-4)
    if (_currentPage >= 1 && _currentPage <= 4) {
      final c = SellGadgetsController.to;

      // Default: show Next button
      bool showNextButton = true;

      // Special logic for Page 1 (Group 2) AND Page 4 (Group 5): single-select pages
      // Hide Next until the last revealed attribute has a selection
      if (_currentPage == 1 || _currentPage == 4) {
        final List<AttributeData>? attrs = switch (_currentPage) {
          1 => c.groupTwoAttributeData.value.data,
          4 => c.groupFiveAttributeData.value.data,
          _ => null,
        };

        if (attrs != null && attrs.isNotEmpty) {
          final Set<int> revealed = _revealedAttributes[_currentPage]!;
          if (revealed.isNotEmpty) {
            // Get the last revealed attribute index (sequential, so .last is safe)
            final int lastRevealedIndex = revealed.last;
            final AttributeData lastAttr = attrs[lastRevealedIndex];
            final String key = lastAttr.productFieldId.toString();

            // Check if user has selected any option for the current (last revealed) attribute
            showNextButton = selectedSingleOptions[key] != null && selectedSingleOptions[key]!.isNotEmpty;
          }
        }
      }

      // For Pages 2 and 3 (multi-select), Next is always shown (no change)

      if (!showNextButton) {
        return const SizedBox.shrink();
      }

      // Normal logic for Next/Finish text
      int nextTarget = _currentPage + 1;
      while (nextTarget <= 4) {
        final bool isEmpty = switch (nextTarget) {
          1 => (c.groupTwoAttributeData.value.data?.isEmpty ?? true),
          2 => (c.groupThreeAttributeData.value.data?.isEmpty ?? true),
          3 => (c.groupFourAttributeData.value.data?.isEmpty ?? true),
          4 => (c.groupFiveAttributeData.value.data?.isEmpty ?? true),
          _ => true,
        };
        if (!isEmpty) break;
        nextTarget++;
      }
      final bool isLast = nextTarget > 4;

      return Padding(
        padding: const EdgeInsets.all(12),
        child: CommonButton(
          onPressed: _navigateToNextAttributePage,
          text: isLast ? "Finish Evaluation" : "Next",
          color: AppColors.primaryColor,
          foregroundColor: AppColors.whiteColor,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _revealNextAttribute(int pageIndex, int currentAttrIndex) {
    setState(() {
      final revealed = _revealedAttributes[pageIndex]!;
      final int attrsLength = switch (pageIndex) {
        1 =>
          SellGadgetsController.to.groupTwoAttributeData.value.data?.length ??
              0,
        2 =>
          SellGadgetsController.to.groupThreeAttributeData.value.data?.length ??
              0,
        3 =>
          SellGadgetsController.to.groupFourAttributeData.value.data?.length ??
              0,
        4 =>
          SellGadgetsController.to.groupFiveAttributeData.value.data?.length ??
              0,
        _ => 0,
      };
      if (currentAttrIndex + 1 < attrsLength) {
        revealed.add(currentAttrIndex + 1);
      }
    });
  }

  Widget _buildSingleSelectItem({
    required AttributeData attribute,
    required String groupId,
    required int attrIndex,
    required int pageIndex,
    bool vertical = false,
  }) {
    final key = attribute.productFieldId.toString();
    final selected = selectedSingleOptions[key];
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            attribute.name ?? '',
            fontSize: screenWidth * 0.040,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 10),
          vertical
              ? GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2,
                  ),
                  itemCount: 4,
                  itemBuilder: (ctx, i) {
                    final opt = attribute.options![i];
                    final label = opt.label ?? '';
                    final isSel = selected == label;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSingleOptions[key] = label;
                          fieldAnswers[groupId]![key] = {"value": label};
                        });
                        _revealNextAttribute(pageIndex, attrIndex);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppColors.primaryColor
                              : AppColors.whiteColor,
                          border: Border.all(
                            color: isSel
                                ? AppColors.primaryColor
                                : Colors.grey.shade300,
                            width: isSel ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20.0,
                            vertical: 12.0,
                          ),
                          child: Center(
                            child: CommonText(
                              label,
                              fontSize: 15,
                              textAlign: TextAlign.left,
                              fontWeight: FontWeight.w500,
                              color: isSel
                                  ? AppColors.whiteColor
                                  : AppColors.blackColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.63,
                  ),
                  itemCount: attribute.options?.length ?? 0,
                  itemBuilder: (ctx, i) {
                    final opt = attribute.options![i];
                    final label = opt.label ?? '';
                    final isSel = selected == label;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSingleOptions[key] = label;
                          fieldAnswers[groupId]![key] = {"value": label};
                        });
                        _revealNextAttribute(pageIndex, attrIndex);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 150,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSel
                                          ? AppColors.primaryColor
                                          : AppColors.textGrey.withAlpha(40),
                                      width: isSel ? 1.9 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: CustomNetworkImage(
                                    imageUrl: opt.iconUrl ?? '',
                                    height: screenHeight * 0.12,
                                    width: 120,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: 90,
                              child: CommonText(
                                label,
                                fontSize: screenWidth * 0.026,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildMultiSelectItem({
    required AttributeData attribute,
    required String groupId,
    required int attrIndex,
    required int pageIndex,
  }) {
    final key = attribute.productFieldId.toString();
    final selected = selectedMultiOptions[key] ?? <String>{};
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            attribute.name ?? '',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.80,
            ),
            itemCount: attribute.options?.length ?? 0,
            itemBuilder: (ctx, i) {
              final opt = attribute.options![i];
              final label = opt.label ?? '';
              final isSel = selected.contains(label);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    final wasEmpty = selected.isEmpty;

                    if (isSel) {
                      selected.remove(label);
                    } else {
                      selected.add(label);
                    }

                    if (selected.isEmpty) {
                      selectedMultiOptions.remove(key);
                      fieldAnswers[groupId]!.remove(key);
                    } else {
                      selectedMultiOptions[key] = selected;
                      fieldAnswers[groupId]![key] = {
                        "values": selected.toList(),
                      };
                    }

                    if (wasEmpty && selected.isNotEmpty) {
                      _revealNextAttribute(pageIndex, attrIndex);
                    }
                  });
                },
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSel
                                  ? AppColors.primaryColor
                                  : AppColors.textGrey.withAlpha(40),
                              width: isSel ? 1.9 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: CustomNetworkImage(
                              imageUrl: opt.iconUrl ?? '',
                              height: screenHeight * 0.08,
                              width: screenWidth * 0.25,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        CommonText(
                          label,
                          fontSize: screenWidth * 0.026,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      bottomNavigationBar: _buildBottomNavigation(),
      appBar: CommonAppBar(
        title: "Let's Evaluate your device",
        centerTitle: true,
        leadingIcon: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.chevron_left),
        ),
      ),
      body: Obx(() {
        final data = SellGadgetsController.to.qaResponseModel.data;

        if (qaQuestions.isEmpty && data != null) {
          qaQuestions = List.from(data);
        }

        if (SellGadgetsController.to.isLoading.value) {
          return const CommonLoader();
        }

        if (data == null || data.isEmpty) {
          return const Center(child: CommonText("No Questions"));
        }

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Column(
                children: [
                  if (_currentPage == 0) ...[
                    CommonText(
                      "We need a few more details about your device!",
                      fontWeight: FontWeight.w500,
                      fontSize: screenWidth * 0.035,
                      color: AppColors.blackColor,
                    ),
                    SizedBox(height: screenHeight * 0.01),
                  ],
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          offset: Offset(0, 4),
                          blurRadius: 12,
                          color: Colors.black26,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 25,
                      ),
                      child: Row(
                        children: [
                          CustomNetworkImage(
                            imageUrl:
                                SellGadgetsController.to.deviceUrl.value ?? '',
                            height: screenWidth * 0.25,
                            fit: BoxFit.contain,
                            placeholder: const Icon(Icons.devices, size: 50),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CommonText(
                                  SellGadgetsController.to.deviceName.value ??
                                      '',
                                  fontWeight: FontWeight.w600,
                                  fontSize: screenWidth * 0.048,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primaryColor,
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: CommonText(
                                    SellGadgetsController.to.capacity.value,
                                    fontSize: screenWidth * 0.028,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.016),
                                SizedBox(
                                  height: 10,
                                  width: screenWidth * 0.55,
                                  child: LinearProgressIndicator(
                                    value: _progressValue,
                                    backgroundColor: AppColors.textGrey
                                        .withAlpha(40),
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppColors.darkGreenColor,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                    _progressValue = page == 0 ? 0.25 : 0.25 + (page * 0.15);
                    if (page == 4) _progressValue = 0.85;
                  });
                },
                children: [
                  // Page 0: QA questions
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: List.generate(data.length, (i) {
                          final q = data[i];
                          // Enable question only if all previous questions are answered
                          bool isEnabled = true;
                          for (int j = 0; j < i; j++) {
                            if (selectedAnswers[j] == null) {
                              isEnabled = false;
                              break;
                            }
                          }

                          return _QAPage(
                            title: q.name ?? '',
                            desc: q.description ?? '',
                            qNo: (i + 1).toString(),
                            index: i,
                            isEnabled: isEnabled,           // ← NEW: conditional
                            selectedAnswer: selectedAnswers[i],
                            onAnswerSelected: (ans) => _onAnswerSelected(i, ans, q.id ?? 0),
                          );
                        }),
                      ),
                    ),
                  ),

                  // Page 1: Group 2
                  Obx(() {
                    final attrs =
                        SellGadgetsController
                            .to
                            .groupTwoAttributeData
                            .value
                            .data ??
                        [];
                    final revealed = _revealedAttributes[1]!;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < attrs.length; i++)
                            if (revealed.contains(i))
                              _buildSingleSelectItem(
                                attribute: attrs[i],
                                groupId: "2",
                                attrIndex: i,
                                pageIndex: 1,
                              ),
                        ],
                      ),
                    );
                  }),

                  // Page 2: Group 3
                  Obx(() {
                    final attrs =
                        SellGadgetsController
                            .to
                            .groupThreeAttributeData
                            .value
                            .data ??
                        [];
                    final revealed = _revealedAttributes[2]!;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < attrs.length; i++)
                            if (revealed.contains(i))
                              _buildMultiSelectItem(
                                attribute: attrs[i],
                                groupId: "3",
                                attrIndex: i,
                                pageIndex: 2,
                              ),
                        ],
                      ),
                    );
                  }),

                  // Page 3: Group 4
                  Obx(() {
                    final attrs =
                        SellGadgetsController
                            .to
                            .groupFourAttributeData
                            .value
                            .data ??
                        [];
                    final revealed = _revealedAttributes[3]!;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < attrs.length; i++)
                            if (revealed.contains(i))
                              _buildMultiSelectItem(
                                attribute: attrs[i],
                                groupId: "4",
                                attrIndex: i,
                                pageIndex: 3,
                              ),
                        ],
                      ),
                    );
                  }),

                  // Page 4: Group 5
                  Obx(() {
                    final attrs =
                        SellGadgetsController
                            .to
                            .groupFiveAttributeData
                            .value
                            .data ??
                        [];
                    final revealed = _revealedAttributes[4]!;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < attrs.length; i++)
                            if (revealed.contains(i))
                              _buildSingleSelectItem(
                                attribute: attrs[i],
                                groupId: "5",
                                attrIndex: i,
                                pageIndex: 4,
                                vertical: true,
                              ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _QAPage extends StatelessWidget {
  final String title;
  final String desc;
  final String qNo;
  final int index;
  final bool isEnabled;
  final String? selectedAnswer;
  final void Function(String) onAnswerSelected;

  const _QAPage({
    required this.title,
    required this.desc,
    required this.qNo,
    required this.index,
    required this.isEnabled,
    this.selectedAnswer,
    required this.onAnswerSelected,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final isYes = selectedAnswer == 'Yes';
    final isNo = selectedAnswer == 'No';

    Color yesBg = isYes ? AppColors.darkGreenColor : AppColors.whiteColor;
    Color yesText = isYes ? AppColors.whiteColor : AppColors.darkGreenColor;
    Color yesBorder = isYes ? AppColors.darkGreenColor : AppColors.primaryColor;

    Color noBg = isNo ? Colors.red.shade600 : AppColors.whiteColor;
    Color noText = isNo ? AppColors.whiteColor : AppColors.textGrey;
    Color noBorder = isNo ? Colors.red.shade600 : AppColors.lightGreyColor;

    if (!isEnabled) {
      yesBg = AppColors.lightGreyColor;
      yesText = AppColors.textGrey;
      yesBorder = AppColors.lightGreyColor;

      noBg = AppColors.lightGreyColor;
      noText = AppColors.textGrey;
      noBorder = AppColors.lightGreyColor;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            "$qNo. $title",
            fontSize: screenWidth * 0.040,
            color: isEnabled ? AppColors.blackColor : AppColors.textGrey,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 4),
          CommonText(
            desc,
            color: isEnabled
                ? AppColors.textGrey
                : AppColors.textGrey.withOpacity(0.5),
            fontSize: screenWidth * 0.030,
            fontWeight: FontWeight.w400,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                height: 50,
                width: 100,
                child: CommonButton(
                  onPressed: isEnabled ? () => onAnswerSelected('Yes') : null,
                  color: yesBg,
                  foregroundColor: yesText,
                  borderRadius: 12,
                  borderSide: BorderSide(
                    color: yesBorder,
                    width: isYes ? 0 : 1.2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(
                        isYes ? Icons.check_circle : Icons.check_circle_outline,
                        color: isYes
                            ? AppColors.whiteColor
                            : AppColors.darkGreenColor,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      CommonText(
                        "Yes",
                        color: yesText,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 50,
                width: 100,
                child: CommonButton(
                  onPressed: isEnabled ? () => onAnswerSelected('No') : null,
                  color: noBg,
                  foregroundColor: noText,
                  borderRadius: 12,
                  borderSide: BorderSide(
                    color: noBorder,
                    width: isNo ? 0 : 1.2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isNo
                            ? CupertinoIcons.clear_circled_solid
                            : CupertinoIcons.clear_circled,
                        color: isNo
                            ? AppColors.whiteColor
                            : AppColors.blackColor,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      CommonText(
                        "No",
                        color: noText,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
