class PushMessage {
  const PushMessage({this.title, this.body, this.data = const <String, String>{}});

  final String? title;
  final String? body;
  final Map<String, String> data;
}
