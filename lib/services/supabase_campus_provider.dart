import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/demo_data.dart';
import '../models/campus_models.dart';
import 'integration_ports.dart';

class SupabaseCampusProvider implements CampusDataProvider {
  SupabaseCampusProvider(this._client);

  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  final SupabaseClient _client;

  static bool get isConfigured =>
      _supabaseUrl.isNotEmpty && _supabasePublishableKey.isNotEmpty;

  static String? get configurationError {
    if (_supabaseUrl.isEmpty && _supabasePublishableKey.isEmpty) return null;
    if (_supabaseUrl.isEmpty) return 'SUPABASE_URL is missing.';
    if (_supabasePublishableKey.isEmpty) {
      return 'SUPABASE_PUBLISHABLE_KEY is missing.';
    }
    return null;
  }

  static Future<SupabaseCampusProvider?> initialize() async {
    if (!isConfigured) return null;
    final client = await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabasePublishableKey,
    );
    return SupabaseCampusProvider(client.client);
  }

  String? get currentUserId => _client.auth.currentUser?.id;

  String? get currentUserEmail => _client.auth.currentUser?.email;

  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) => _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) => _client.auth.signUp(email: email, password: password);

  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<List<StudyTask>> loadTasks() async {
    final userId = currentUserId;
    if (userId == null) {
      throw StateError('Sign in before loading study tasks.');
    }

    final rows = await _client
        .from('study_tasks')
        .select('id,title,course,due_label,priority,is_complete')
        .eq('user_id', userId)
        .order('created_at');
    return rows.map(_taskFromRow).toList();
  }

  Future<void> seedStarterTasks() async {
    final userId = currentUserId;
    if (userId == null) {
      throw StateError('Sign in before creating starter tasks.');
    }
    for (final task in demoTasks) {
      if (currentUserId != userId) {
        throw StateError('The signed-in account changed during task setup.');
      }
      await _saveTaskForUser(task, userId);
    }
  }

  @override
  Future<void> saveTask(StudyTask task) async {
    final userId = currentUserId;
    if (userId == null) {
      throw StateError('Sign in before saving study tasks.');
    }
    await _saveTaskForUser(task, userId);
  }

  Future<void> _saveTaskForUser(StudyTask task, String userId) async {
    await _client.from('study_tasks').upsert({
      'user_id': userId,
      'id': task.id,
      'title': task.title,
      'course': task.course,
      'due_label': task.dueLabel,
      'priority': task.priority.name,
      'is_complete': task.isComplete,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,id');
  }

  StudyTask _taskFromRow(Map<String, dynamic> row) => StudyTask(
    id: row['id'] as String,
    title: row['title'] as String,
    course: row['course'] as String,
    dueLabel: row['due_label'] as String,
    priority: TaskPriority.values.byName(row['priority'] as String),
    isComplete: row['is_complete'] as bool,
  );
}
