class MemoModel {
  final int? memoId;
  final int userId;
  final String title;
  final DateTime reminderTime;
  final String location;
  final int sentimentScore;
  final bool isTimeTriggered;
  final bool isLocationTriggered;
  final String rawText;
  final DateTime createdAt;

  MemoModel({
    this.memoId,
    required this.userId,
    required this.title,
    required this.reminderTime,
    required this.location,
    required this.sentimentScore,
    required this.isTimeTriggered,
    required this.isLocationTriggered,
    required this.rawText,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'title': title,
      'reminder_time': reminderTime.toIso8601String(),
      'location': location,
      'sentiment_score': sentimentScore,
      'is_time_triggered': isTimeTriggered ? 1 : 0,
      'is_location_triggered': isLocationTriggered ? 1 : 0,
      'raw_text': rawText,
      'created_at': createdAt.toIso8601String(),
    };
    if (memoId != null) map['memo_id'] = memoId;
    return map;
  }

  factory MemoModel.fromMap(Map<String, dynamic> map) {
    return MemoModel(
      memoId: map['memo_id'] as int?,
      userId: map['user_id'] as int,
      title: map['title'] as String,
      reminderTime: DateTime.parse(map['reminder_time'] as String),
      location: (map['location'] as String?) ?? '',
      sentimentScore: (map['sentiment_score'] as int?) ?? 0,
      isTimeTriggered: (map['is_time_triggered'] as int?) == 1,
      isLocationTriggered: (map['is_location_triggered'] as int?) == 1,
      rawText: (map['raw_text'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  MemoModel copyWith({
    int? memoId,
    int? userId,
    String? title,
    DateTime? reminderTime,
    String? location,
    int? sentimentScore,
    bool? isTimeTriggered,
    bool? isLocationTriggered,
    String? rawText,
    DateTime? createdAt,
  }) {
    return MemoModel(
      memoId: memoId ?? this.memoId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      reminderTime: reminderTime ?? this.reminderTime,
      location: location ?? this.location,
      sentimentScore: sentimentScore ?? this.sentimentScore,
      isTimeTriggered: isTimeTriggered ?? this.isTimeTriggered,
      isLocationTriggered: isLocationTriggered ?? this.isLocationTriggered,
      rawText: rawText ?? this.rawText,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
