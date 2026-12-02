import '../../design/components/display.dart';
import 'category.dart';
import 'user.dart';

enum ProjectStatus {
  open('OPEN', '모집중', PBadgeTone.brand),
  inProgress('IN_PROGRESS', '진행중', PBadgeTone.info),
  completed('COMPLETED', '완료', PBadgeTone.success),
  cancelled('CANCELLED', '마감', PBadgeTone.neutral);

  const ProjectStatus(this.key, this.label, this.tone);
  final String key;
  final String label;
  final PBadgeTone tone;

  static ProjectStatus fromKey(String? key) =>
      values.firstWhere((s) => s.key == key, orElse: () => ProjectStatus.open);
}

DateTime? _date(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();

/// 목록용 의뢰
class ProjectItem {
  const ProjectItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.budget,
    required this.negotiable,
    required this.status,
    required this.createdAt,
    required this.client,
    this.deadline,
    this.freelancerId,
    this.proposalCount = 0,
    this.likeCount = 0,
    this.chatCount = 0,
    this.isLiked = false,
  });

  final String id;
  final String title;
  final String summary;
  final ProjectCategory category;
  final int budget;
  final bool negotiable;
  final ProjectStatus status;
  final DateTime createdAt;
  final DateTime? deadline;
  final UserSummary client;
  final String? freelancerId;
  final int proposalCount;
  final int likeCount;
  final int chatCount;
  final bool isLiked;

  factory ProjectItem.fromJson(Map<String, dynamic> json) => ProjectItem(
        id: json['id'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String? ?? json['description'] as String? ?? '',
        category: ProjectCategory.fromKey(json['category'] as String?),
        budget: json['budget'] as int,
        negotiable: json['negotiable'] as bool? ?? false,
        status: ProjectStatus.fromKey(json['status'] as String?),
        createdAt: _date(json['createdAt'])!,
        deadline: _date(json['deadline']),
        client: UserSummary.fromJson(json['client'] as Map<String, dynamic>),
        freelancerId: json['freelancerId'] as String?,
        proposalCount: json['proposalCount'] as int? ?? 0,
        likeCount: json['likeCount'] as int? ?? 0,
        chatCount: json['chatCount'] as int? ?? 0,
        isLiked: json['isLiked'] as bool? ?? false,
      );
}

class ProjectPage {
  const ProjectPage(this.items, this.nextCursor);
  final List<ProjectItem> items;
  final String? nextCursor;
}

/// 상세용 의뢰
class ProjectDetail extends ProjectItem {
  const ProjectDetail({
    required super.id,
    required super.title,
    required super.summary,
    required super.category,
    required super.budget,
    required super.negotiable,
    required super.status,
    required super.createdAt,
    required super.client,
    super.deadline,
    super.freelancerId,
    super.proposalCount,
    super.likeCount,
    super.chatCount,
    super.isLiked,
    required this.description,
    required this.viewCount,
    required this.clientStats,
    this.freelancer,
    this.isOwner = false,
    this.isAssignee = false,
    this.myProposal,
    this.myReviewRating,
    this.myChatRoomId,
  });

  final String description;
  final int viewCount;
  final UserStats clientStats;
  final UserSummary? freelancer;
  final bool isOwner;
  final bool isAssignee;
  final Proposal? myProposal;
  final int? myReviewRating;
  final String? myChatRoomId;

  bool get hasReviewed => myReviewRating != null;
  bool get canPropose =>
      !isOwner &&
      status == ProjectStatus.open &&
      (myProposal == null || myProposal!.status == ProposalStatus.withdrawn);

  ProjectDetail copyWithLike({required bool isLiked, required int likeCount}) => ProjectDetail(
        id: id,
        title: title,
        summary: summary,
        category: category,
        budget: budget,
        negotiable: negotiable,
        status: status,
        createdAt: createdAt,
        deadline: deadline,
        client: client,
        freelancerId: freelancerId,
        proposalCount: proposalCount,
        likeCount: likeCount,
        chatCount: chatCount,
        isLiked: isLiked,
        description: description,
        viewCount: viewCount,
        clientStats: clientStats,
        freelancer: freelancer,
        isOwner: isOwner,
        isAssignee: isAssignee,
        myProposal: myProposal,
        myReviewRating: myReviewRating,
        myChatRoomId: myChatRoomId,
      );

  factory ProjectDetail.fromJson(Map<String, dynamic> json) {
    final base = ProjectItem.fromJson({...json, 'summary': ''});
    final clientJson = json['client'] as Map<String, dynamic>;
    return ProjectDetail(
      id: base.id,
      title: base.title,
      summary: '',
      category: base.category,
      budget: base.budget,
      negotiable: base.negotiable,
      status: base.status,
      createdAt: base.createdAt,
      deadline: base.deadline,
      client: base.client,
      freelancerId: base.freelancerId,
      proposalCount: base.proposalCount,
      likeCount: base.likeCount,
      chatCount: base.chatCount,
      isLiked: base.isLiked,
      description: json['description'] as String,
      viewCount: json['viewCount'] as int? ?? 0,
      clientStats: UserStats.fromJson(clientJson['stats'] as Map<String, dynamic>?),
      freelancer: json['freelancer'] == null
          ? null
          : UserSummary.fromJson(json['freelancer'] as Map<String, dynamic>),
      isOwner: json['isOwner'] as bool? ?? false,
      isAssignee: json['isAssignee'] as bool? ?? false,
      myProposal: json['myProposal'] == null
          ? null
          : Proposal.fromJson(json['myProposal'] as Map<String, dynamic>),
      myReviewRating: (json['myReview'] as Map<String, dynamic>?)?['rating'] as int?,
      myChatRoomId: json['myChatRoomId'] as String?,
    );
  }
}

enum ProposalStatus {
  pending('PENDING', '검토중', PBadgeTone.warning),
  accepted('ACCEPTED', '선택됨', PBadgeTone.success),
  rejected('REJECTED', '미선택', PBadgeTone.neutral),
  withdrawn('WITHDRAWN', '취소함', PBadgeTone.neutral);

  const ProposalStatus(this.key, this.label, this.tone);
  final String key;
  final String label;
  final PBadgeTone tone;

  static ProposalStatus fromKey(String? key) =>
      values.firstWhere((s) => s.key == key, orElse: () => ProposalStatus.pending);
}

class Proposal {
  const Proposal({
    required this.id,
    required this.projectId,
    required this.price,
    required this.durationDays,
    required this.message,
    required this.status,
    required this.createdAt,
    this.freelancer,
    this.chatRoomId,
    this.project,
  });

  final String id;
  final String projectId;
  final int price;
  final int durationDays;
  final String message;
  final ProposalStatus status;
  final DateTime createdAt;
  final UserSummary? freelancer;
  final String? chatRoomId;
  final ProposalProject? project;

  factory Proposal.fromJson(Map<String, dynamic> json) => Proposal(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        price: json['price'] as int,
        durationDays: json['durationDays'] as int,
        message: json['message'] as String,
        status: ProposalStatus.fromKey(json['status'] as String?),
        createdAt: _date(json['createdAt'])!,
        freelancer: json['freelancer'] == null
            ? null
            : UserSummary.fromJson(json['freelancer'] as Map<String, dynamic>),
        chatRoomId: json['chatRoomId'] as String?,
        project: json['project'] == null
            ? null
            : ProposalProject.fromJson(json['project'] as Map<String, dynamic>),
      );
}

/// 내 지원 목록에 포함되는 의뢰 요약
class ProposalProject {
  const ProposalProject({
    required this.id,
    required this.title,
    required this.category,
    required this.budget,
    required this.status,
    required this.client,
  });

  final String id;
  final String title;
  final ProjectCategory category;
  final int budget;
  final ProjectStatus status;
  final UserSummary client;

  factory ProposalProject.fromJson(Map<String, dynamic> json) => ProposalProject(
        id: json['id'] as String,
        title: json['title'] as String,
        category: ProjectCategory.fromKey(json['category'] as String?),
        budget: json['budget'] as int,
        status: ProjectStatus.fromKey(json['status'] as String?),
        client: UserSummary.fromJson(json['client'] as Map<String, dynamic>),
      );
}
