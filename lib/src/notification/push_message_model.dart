class PushMessage {
  const PushMessage({this.title, this.body, this.data = const <String, String>{}});

  final String? title;
  final String? body;
  final Map<String, String> data;

  @override
  String toString() => 'PushMessage(title: $title, body: $body, data: $data)';
}
