class AttachmentModel {
  final String  url;
  final String  publicId; //donner à chaque fichier uploadé un identifiant unique sur Cloudinary
  final String  name;
  final String  type;
  final int?    sizeBytes;
  final String? mimeType;

  const AttachmentModel({
    required this.url,
    required this.publicId, // ✅ ajouté
    required this.name,
    required this.type,
    this.sizeBytes,
    this.mimeType,
  });

  bool get isImage => type == 'image';

  String get formattedSize {
    if (sizeBytes == null) return '';
    if (sizeBytes! < 1024) return '${sizeBytes}B';
    if (sizeBytes! < 1024 * 1024) {
  return '${(sizeBytes! / 1024).toStringAsFixed(1)}KB';
}
    return '${(sizeBytes! / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  factory AttachmentModel.fromMap(Map<String, dynamic> m) =>
      AttachmentModel(
        url:       m['url']       ?? '',
        publicId:  m['publicId']  ?? '', // ✅ ajouté
        name:      m['name']      ?? '',
        type:      m['type']      ?? 'file',
        sizeBytes: m['sizeBytes'],
        mimeType:  m['mimeType'],
      );

  Map<String, dynamic> toMap() => {
    'url':       url,
    'publicId':  publicId, // ✅ ajouté
    'name':      name,
    'type':      type,
    'sizeBytes': sizeBytes,
    'mimeType':  mimeType,
  };
}