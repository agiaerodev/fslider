class SlideModel {
  final int id;
  final String title;
  final String description;
  final String summary;
  final String imageUrl;
  final String url;
  final String target;

  SlideModel({
    required this.id,
    required this.title,
    required this.description,
    required this.summary,
    required this.imageUrl,
    this.url = '',
    this.target = '',
  });

  factory SlideModel.fromJson(Map<String, dynamic> json) {
    return SlideModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      imageUrl: (json['mainimageUrl'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      target: (json['target'] ?? '').toString(),
    );
  }
}

class SliderModel {
  final int id;
  final String name;
  final String systemName;
  final List<SlideModel> slides;

  SliderModel({
    required this.id,
    required this.name,
    required this.slides,
    required this.systemName
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    final slidesData = json['slides'];
    List<SlideModel> parsedSlides = [];
    
    if (slidesData is List) {
      parsedSlides = slidesData
          .where((item) => item != null)
          .map((item) => SlideModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return SliderModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: (json['name'] ?? '').toString(),
      systemName: (json['systemName'] ?? '').toString(),
      slides: parsedSlides,
    );
  }
}
