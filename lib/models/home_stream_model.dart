class HomeCourse {
  final String title;
  final String image;
  final String className;
  final String subject;

  const HomeCourse({
    required this.title,
    required this.image,
    required this.className,
    required this.subject,
  });

  factory HomeCourse.fromJson(Map<String, dynamic> json) {
    return HomeCourse(
      title: json['title']?.toString() ?? json['name']?.toString() ?? '',
      image:
          json['image']?.toString() ??
          json['thumbnail']?.toString() ??
          json['course_image']?.toString() ??
          '',
      className:
          json['className']?.toString() ??
          json['class_name']?.toString() ??
          json['course_class']?.toString() ??
          '',
      subject: json['subject']?.toString() ?? '',
    );
  }
}

class HomeStream {
  final String title;
  final List<HomeCourse> courses;

  const HomeStream({required this.title, required this.courses});

  factory HomeStream.fromJson(Map<String, dynamic> json) {
    final rawCourses =
        json['courses'] as List<dynamic>? ??
        json['data'] as List<dynamic>? ??
        json['items'] as List<dynamic>? ??
        [];

    return HomeStream(
      title: json['title']?.toString() ?? json['name']?.toString() ?? 'Courses',
      courses: rawCourses
          .whereType<Map<String, dynamic>>()
          .map(HomeCourse.fromJson)
          .toList(),
    );
  }

  factory HomeStream.empty() {
    return const HomeStream(title: 'Courses', courses: []);
  }
}
