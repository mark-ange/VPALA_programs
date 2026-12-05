const checklistItems = <String>[
  'The classroom is free from trash and waste materials.',
  'The lights are turned off.',
  'The fan/air conditioning system is turned off.',
  'Electric outlets are free from unnecessary plug-ins.',
  'Blackboard/whiteboard is cleaned up.',
  'Chairs and tables are arranged in an orderly manner.',
  'Teachers are conducting classes.',
  'Students stay inside the room beyond class hours.',
];

class ClassroomReport {
  const ClassroomReport({
    required this.id,
    required this.date,
    required this.time,
    required this.campus,
    required this.room,
    required this.answers,
    required this.itemComments,
    required this.comment,
    required this.inspector,
    required this.createdAt,
  });

  final String id;
  final String date;
  final String time;
  final String campus;
  final String room;
  final List<String> answers;
  final List<String> itemComments;
  final String comment;
  final String inspector;
  final String createdAt;

  int get yesCount => answers.where((answer) => answer == 'yes').length;
  int get noCount => answers.where((answer) => answer == 'no').length;

  Map<String, Object?> toJson() => {
        'id': id,
        'date': date,
        'time': time,
        'campus': campus,
        'room': room,
        'answers': answers,
        'itemComments': itemComments,
        'comment': comment,
        'inspector': inspector,
        'createdAt': createdAt,
      };

  factory ClassroomReport.fromJson(Object? value) {
    final map = value;
    if (map is! Map<String, dynamic>) {
      throw const FormatException('Report must be a JSON object.');
    }

    final answers = map['answers'];
    if (answers is! List ||
        answers.length != checklistItems.length ||
        answers.any((answer) => answer != 'yes' && answer != 'no')) {
      throw const FormatException('Report checklist answers are invalid.');
    }

    final comments = map['itemComments'];
    final List<String> itemComments;
    if (comments == null) {
      itemComments = List<String>.filled(checklistItems.length, '');
    } else if (comments is List &&
        comments.length == checklistItems.length &&
        comments.every((comment) => comment is String)) {
      itemComments = comments.cast<String>().toList();
    } else {
      throw const FormatException('Report checklist notes are invalid.');
    }

    final commentValue = map['comment'];
    if (commentValue != null && commentValue is! String) {
      throw const FormatException('Report closing comment is invalid.');
    }

    final createdAtValue = map['createdAt'];
    if (createdAtValue != null && createdAtValue is! String) {
      throw const FormatException('Report creation date is invalid.');
    }

    String requiredString(String key) {
      final field = map[key];
      if (field is! String) {
        throw FormatException('Report field "$key" is missing or invalid.');
      }
      return field;
    }

    return ClassroomReport(
      id: requiredString('id'),
      date: requiredString('date'),
      time: requiredString('time'),
      campus: requiredString('campus'),
      room: requiredString('room'),
      answers: answers.cast<String>().toList(),
      itemComments: itemComments,
      comment: commentValue is String ? commentValue : '',
      inspector: requiredString('inspector'),
      createdAt: createdAtValue is String
          ? createdAtValue
          : DateTime.now().toIso8601String(),
    );
  }
}
