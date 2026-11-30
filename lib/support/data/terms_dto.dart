class TermsDto {
  const TermsDto({
    required this.version,
    required this.language,
    required this.title,
    required this.content,
    required this.updatedOn,
  });

  final String version;
  final String language;
  final String title;
  final String content;
  final String updatedOn;

  factory TermsDto.fromJson(Map<String, dynamic> json) => TermsDto(
    version: json['version'] as String,
    language: json['language'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    updatedOn: json['updatedOn'] as String,
  );
}