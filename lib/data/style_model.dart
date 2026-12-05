class StyleModel {
  const StyleModel({
    required this.id,
    required this.title,
    required this.prompt,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String prompt;
  final String imageUrl;

  factory StyleModel.fromJson(Map<String, dynamic> json) => StyleModel(
    id: json['id'] as String,
    title: json['title'] as String,
    prompt: json['prompt'] as String,
    imageUrl: json['image'] as String,
  );
}
