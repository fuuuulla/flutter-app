class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName = 'dgj5vk7ry';

  static const String uploadPreset =
      'chatnotes_upload';

  static String get imageUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

  static String get fileUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/raw/upload';
}