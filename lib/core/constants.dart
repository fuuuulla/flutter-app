class AppConstants {
  AppConstants._();

  // Firestore collections
  static const String usersCol         = 'users';
  static const String conversationsCol = 'conversations';
  static const String messagesCol      = 'messages';
  static const String notesCol         = 'notes';

  // Storage paths sont suppremer car ont a travailler avec claudinary

  // static const String chatImagesPath   = 'chats/{convId}/images';
  // static const String chatFilesPath    = 'chats/{convId}/files';
  // static const String avatarsPath      = 'users/{userId}/avatar';

  // FCM = notifications
  static const String fcmTopicPrefix   = 'conv_';
  static const String notifChannelId   = 'chatenotes';
  static const String notifChannelName = 'Chatnotes Notifications';

  // Pagination
  static const int messagesPageSize    = 30;
  static const int conversationsLimit  = 50;

  // Upload limits
  static const int maxImageSizeMb      = 10;
  static const int maxFileSizeMb       = 25;

  // Conversation types
  static const String typeGroup        = 'group';
  static const String typeDirect       = 'direct';

  // Message types
  static const String msgText          = 'text';
  static const String msgImage         = 'image';
  static const String msgFile          = 'file';
  static const String msgNote          = 'note';
}