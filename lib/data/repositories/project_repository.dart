import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import '../models/project.dart';

class ProjectInput {
  const ProjectInput({
    required this.title,
    required this.description,
    required this.category,
    required this.budget,
    required this.negotiable,
    this.deadline,
  });

  final String title;
  final String description;
  final String category;
  final int budget;
  final bool negotiable;
  final DateTime? deadline;

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'category': category,
    'budget': budget,
    'negotiable': negotiable,
    'deadline': deadline == null
        ? null
        : DateTime.utc(
            deadline!.year,
            deadline!.month,
            deadline!.day,
            14,
          ).toIso8601String(),
  };
}

abstract class IProjectRepository {
  Future<ProjectPage> list({String? category, String? query, String? cursor});
  Future<ProjectDetail> get(String id);
  Future<ProjectDetail> create(ProjectInput input);
  Future<ProjectDetail> update(String id, ProjectInput input);
  Future<void> delete(String id);
  Future<({bool isLiked, int likeCount})> setLike(String id, bool liked);
  Future<List<ProjectItem>> mine(String type);
  Future<Proposal> propose(
    String projectId, {
    required int price,
    required int durationDays,
    required String message,
  });
  Future<List<Proposal>> proposals(String projectId);
  Future<List<Proposal>> myProposals();
  Future<void> acceptProposal(String proposalId);
  Future<void> rejectProposal(String proposalId);
  Future<void> withdrawProposal(String proposalId);
  Future<void> complete(String projectId);
  Future<void> close(String projectId);
  Future<void> review(
    String projectId, {
    required int rating,
    required String content,
  });
}

class ProjectRepository implements IProjectRepository {
  ProjectRepository(this._dio);
  final Dio _dio;

  Future<T> _run<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<ProjectPage> list({String? category, String? query, String? cursor}) =>
      _run(() async {
        final res = await _dio.get(
          '/projects',
          queryParameters: {
            'category': ?category,
            if (query != null && query.isNotEmpty) 'q': query,
            'cursor': ?cursor,
          },
        );
        final data = res.data as Map<String, dynamic>;
        return ProjectPage(
          (data['items'] as List)
              .map((e) => ProjectItem.fromJson(e as Map<String, dynamic>))
              .toList(),
          data['nextCursor'] as String?,
        );
      });

  @override
  Future<ProjectDetail> get(String id) => _run(() async {
    final res = await _dio.get('/projects/$id');
    return ProjectDetail.fromJson(res.data as Map<String, dynamic>);
  });

  @override
  Future<ProjectDetail> create(ProjectInput input) => _run(() async {
    final res = await _dio.post('/projects', data: input.toJson());
    return ProjectDetail.fromJson(res.data as Map<String, dynamic>);
  });

  @override
  Future<ProjectDetail> update(String id, ProjectInput input) => _run(() async {
    final res = await _dio.patch('/projects/$id', data: input.toJson());
    return ProjectDetail.fromJson(res.data as Map<String, dynamic>);
  });

  @override
  Future<void> delete(String id) => _run(() => _dio.delete('/projects/$id'));

  @override
  Future<({bool isLiked, int likeCount})> setLike(String id, bool liked) =>
      _run(() async {
        final res = liked
            ? await _dio.post('/projects/$id/like')
            : await _dio.delete('/projects/$id/like');
        final data = res.data as Map<String, dynamic>;
        return (
          isLiked: data['isLiked'] as bool,
          likeCount: data['likeCount'] as int,
        );
      });

  @override
  Future<List<ProjectItem>> mine(String type) => _run(() async {
    final res = await _dio.get(
      '/projects/mine',
      queryParameters: {'type': type},
    );
    return (res.data as List)
        .map((e) => ProjectItem.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<Proposal> propose(
    String projectId, {
    required int price,
    required int durationDays,
    required String message,
  }) => _run(() async {
    final res = await _dio.post(
      '/projects/$projectId/proposals',
      data: {'price': price, 'durationDays': durationDays, 'message': message},
    );
    return Proposal.fromJson(res.data as Map<String, dynamic>);
  });

  @override
  Future<List<Proposal>> proposals(String projectId) => _run(() async {
    final res = await _dio.get('/projects/$projectId/proposals');
    return (res.data as List)
        .map((e) => Proposal.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<List<Proposal>> myProposals() => _run(() async {
    final res = await _dio.get('/proposals/mine');
    return (res.data as List)
        .map((e) => Proposal.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<void> acceptProposal(String proposalId) =>
      _run(() => _dio.post('/proposals/$proposalId/accept'));

  @override
  Future<void> rejectProposal(String proposalId) =>
      _run(() => _dio.post('/proposals/$proposalId/reject'));

  @override
  Future<void> withdrawProposal(String proposalId) =>
      _run(() => _dio.delete('/proposals/$proposalId'));

  @override
  Future<void> complete(String projectId) =>
      _run(() => _dio.post('/projects/$projectId/complete'));

  @override
  Future<void> close(String projectId) =>
      _run(() => _dio.post('/projects/$projectId/close'));

  @override
  Future<void> review(
    String projectId, {
    required int rating,
    required String content,
  }) => _run(
    () => _dio.post(
      '/projects/$projectId/reviews',
      data: {'rating': rating, 'content': content},
    ),
  );
}
