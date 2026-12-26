import 'package:material_ui/material_ui.dart';

import '../models/campus_models.dart';

const demoCourses = <Course>[
  Course(
    name: 'Introduction to Psychology',
    code: 'PSY 101',
    progress: 0.72,
    color: Color(0xFF5267E8),
    icon: Icons.psychology_alt_outlined,
  ),
  Course(
    name: 'Calculus II',
    code: 'MATH 204',
    progress: 0.48,
    color: Color(0xFF28A989),
    icon: Icons.functions_rounded,
  ),
  Course(
    name: 'World Literature',
    code: 'ENG 150',
    progress: 0.86,
    color: Color(0xFFF39A52),
    icon: Icons.auto_stories_outlined,
  ),
];

const demoTasks = <StudyTask>[
  StudyTask(
    id: 'psy-reading',
    title: 'Read chapter 8: Memory',
    course: 'PSY 101',
    dueLabel: 'Today',
    priority: TaskPriority.high,
  ),
  StudyTask(
    id: 'math-problem-set',
    title: 'Complete problem set 6',
    course: 'MATH 204',
    dueLabel: 'Tomorrow',
    priority: TaskPriority.high,
  ),
  StudyTask(
    id: 'eng-notes',
    title: 'Add notes on The Odyssey',
    course: 'ENG 150',
    dueLabel: 'This week',
    priority: TaskPriority.medium,
  ),
  StudyTask(
    id: 'psy-quiz',
    title: 'Review lecture slides',
    course: 'PSY 101',
    dueLabel: 'Next week',
    priority: TaskPriority.low,
    isComplete: true,
  ),
];

const demoResources = <StudyResource>[
  StudyResource(
    title: 'MIT OpenCourseWare',
    provider: 'Massachusetts Institute of Technology',
    description: 'Free course materials, lecture notes, and selected videos.',
    url: 'https://ocw.mit.edu/',
    category: 'Course materials',
    licenseNote: 'Licenses vary by item; check the original resource.',
  ),
  StudyResource(
    title: 'OpenStax',
    provider: 'Rice University',
    description: 'Peer-reviewed, openly licensed textbooks for many subjects.',
    url: 'https://openstax.org/',
    category: 'Textbooks',
    licenseNote: 'Open licenses are listed on each book.',
  ),
  StudyResource(
    title: 'OER Commons',
    provider: 'Institute for the Study of Knowledge Management in Education',
    description: 'A searchable library of open educational resources.',
    url: 'https://oercommons.org/',
    category: 'Resource library',
    licenseNote: 'Review the license attached to each resource.',
  ),
];

const demoGroups = <StudyGroup>[
  StudyGroup(
    name: 'Psych 101 Study Circle',
    course: 'PSY 101',
    members: 8,
    nextSession: 'Today · 4:00 PM',
    color: Color(0xFF5267E8),
  ),
  StudyGroup(
    name: 'Calculus Problem Solvers',
    course: 'MATH 204',
    members: 12,
    nextSession: 'Tomorrow · 6:30 PM',
    color: Color(0xFF28A989),
  ),
  StudyGroup(
    name: 'Lit & Coffee',
    course: 'ENG 150',
    members: 6,
    nextSession: 'Friday · 2:00 PM',
    color: Color(0xFFF39A52),
  ),
];

const demoMusicStations = <MusicStation>[
  MusicStation(
    title: 'Quiet focus',
    description: 'Gentle instrumental sounds for a calm study session.',
    provider: 'Pixabay Music',
    licenseNote: 'Use tracks through the provider under its current license.',
    url: 'https://pixabay.com/music/',
    icon: Icons.spa_outlined,
    color: Color(0xFF28A989),
  ),
  MusicStation(
    title: 'Lo-fi break',
    description: 'A mellow background for reading and review.',
    provider: 'Free Music Archive',
    licenseNote: 'Track licenses differ; confirm permissions with the creator.',
    url: 'https://freemusicarchive.org/',
    icon: Icons.headphones_rounded,
    color: Color(0xFF5267E8),
  ),
  MusicStation(
    title: 'Nature sounds',
    description: 'Ambient rain and outdoor soundscapes.',
    provider: 'Wikimedia Commons',
    licenseNote: 'Check each file page for attribution and reuse terms.',
    url: 'https://commons.wikimedia.org/wiki/Category:Audio_files',
    icon: Icons.park_outlined,
    color: Color(0xFFF39A52),
  ),
];
