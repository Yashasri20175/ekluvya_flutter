class HomeBanner {
  final String title;
  final int order;
  final String bannerImg;
  final String bannerUrl;

  const HomeBanner({
    required this.title,
    required this.order,
    required this.bannerImg,
    required this.bannerUrl,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    return HomeBanner(
      title: json['title']?.toString() ?? '',
      order: json['order'] is int
          ? json['order'] as int
          : int.tryParse(json['order']?.toString() ?? '') ?? 0,
      bannerImg: json['bannerImg']?.toString() ?? '',
      bannerUrl: json['bannerurl']?.toString() ?? '',
    );
  }
}
