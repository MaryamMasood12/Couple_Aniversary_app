/// Splash screen state & data model
class SplashModel {
  final double progress;
  final bool isReady;
  final String statusMessage;

  const SplashModel({
    this.progress = 0.0,
    this.isReady = false,
    this.statusMessage = 'Loading romantic memories...',
  });

  SplashModel copyWith({
    double? progress,
    bool? isReady,
    String? statusMessage,
  }) {
    return SplashModel(
      progress: progress ?? this.progress,
      isReady: isReady ?? this.isReady,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}
