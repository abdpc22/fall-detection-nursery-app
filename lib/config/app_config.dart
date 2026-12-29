/// Central place for values that used to be hard-coded across the app.
class AppConfig {
  AppConfig._();

  // ---- Agora video call (VideoCallScreen) --------------------------------
  // NOTE: a temp token expires after ~24h. For production generate tokens on a
  // server and fetch one per call instead of pasting it here.
  static const agoraAppId = '2dea5278f9a3481987e85487bbd12199';
  static const agoraChannel = 'video';
  static const agoraTempToken =
      '007eJxTYNi942nVBbv/IWuupjzj/ywz/fm2NQlM3d/X/f7WlnfoKl+yAoNRSmqiqZG5RZplorGJhaGlhXmqhamJhXlSUoqhkaGlpTvHlLSGQEaGfxqfmBkZIBDEZ2Uoy0xJzWdgAACgByMx';

  // ---- AI motion-detection server (AiPage) -------------------------------
  // 10.0.2.2 is the Android emulator's alias for the host machine's localhost.
  static const aiServerHost = '10.0.2.2:8000';
  static const aiHttpBase = 'http://$aiServerHost';
  static const aiWebSocketUrl = 'ws://$aiServerHost/ws';

  // ---- Firestore tuning --------------------------------------------------
  /// Firestore's `whereIn` accepts at most 30 values per query.
  static const firestoreWhereInLimit = 30;

  /// A write batch may hold 500 operations; stay below that.
  static const firestoreBatchLimit = 400;

  /// How many of the newest chat messages a conversation loads/streams.
  static const chatMessageLimit = 50;

  /// Repeating events are expanded into one document per occurrence, but only
  /// this far into the future (so "Daily" doesn't create thousands of docs).
  static const recurrenceHorizon = Duration(days: 365);
}
