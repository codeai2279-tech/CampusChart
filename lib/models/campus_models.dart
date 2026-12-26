import 'package:material_ui/material_ui.dart';

class StudyTask {
  const StudyTask({
    required this.id,
    required this.title,
    required this.course,
    required this.dueLabel,
    required this.priority,
    this.isComplete = false,
  });

  final String id;
  final String title;
  final String course;
  final String dueLabel;
  final TaskPriority priority;
  final bool isComplete;

  StudyTask copyWith({bool? isComplete}) => StudyTask(
    id: id,
    title: title,
    course: course,
    dueLabel: dueLabel,
    priority: priority,
    isComplete: isComplete ?? this.isComplete,
  );
}

enum TaskPriority { high, medium, low }

class Course {
  const Course({
    required this.name,
    required this.code,
    required this.progress,
    required this.color,
    required this.icon,
  });

  final String name;
  final String code;
  final double progress;
  final Color color;
  final IconData icon;
}

class StudyResource {
  const StudyResource({
    required this.title,
    required this.provider,
    required this.description,
    required this.url,
    required this.category,
    required this.licenseNote,
  });

  final String title;
  final String provider;
  final String description;
  final String url;
  final String category;
  final String licenseNote;
}

class StudyGroup {
  const StudyGroup({
    required this.name,
    required this.course,
    required this.members,
    required this.nextSession,
    required this.color,
  });

  final String name;
  final String course;
  final int members;
  final String nextSession;
  final Color color;
}

class MusicStation {
  const MusicStation({
    required this.title,
    required this.description,
    required this.provider,
    required this.licenseNote,
    required this.url,
    required this.icon,
    required this.color,
  });

  final String title;
  final String description;
  final String provider;
  final String licenseNote;
  final String url;
  final IconData icon;
  final Color color;
}
