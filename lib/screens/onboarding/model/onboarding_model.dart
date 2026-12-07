/// Onboarding screen item and state model
class OnboardingPageModel {
  final int index;
  final String title;
  final String subtitle;
  final String? imagePath;

  const OnboardingPageModel({
    required this.index,
    required this.title,
    required this.subtitle,
    this.imagePath,
  });
}

class OnboardingStateModel {
  final int currentPage;
  final int totalPages;
  final bool isLastPage;

  const OnboardingStateModel({
    this.currentPage = 0,
    this.totalPages = 3,
    this.isLastPage = false,
  });

  OnboardingStateModel copyWith({
    int? currentPage,
    int? totalPages,
    bool? isLastPage,
  }) {
    return OnboardingStateModel(
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isLastPage: isLastPage ?? this.isLastPage,
    );
  }
}
