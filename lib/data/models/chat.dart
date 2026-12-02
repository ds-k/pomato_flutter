import 'category.dart';
import 'project.dart';
import 'user.dart';

DateTime _date(dynamic v) => DateTime.parse(v as String).toLocal();

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.roomId,
    required this.content,
    required this.createdAt,
    this.senderId,
    this.pending = false,
    this.failed = false,
  });

  final String id;
  final String roomId;
  final String? senderId;
  final String content;
  final DateTime createdAt;
  final bool pending;
  final bool failed;

  bool get isSystem => senderId == null;

  /// 폴링 커서용 UTC ISO 문자열
  String get createdAtIso => createdAt.toUtc().toIso8601String();

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        roomId: json['roomId'] as String,
        senderId: json['senderId'] as String?,
        content: json['content'] as String,
        createdAt: _date(json['createdAt']),
      );
}

class ChatProject {
  const ChatProject({
    required this.id,
    required this.title,
    required this.category,
    required this.budget,
    required this.status,
    required this.clientId,
    this.freelancerId,
  });

  final String id;
  final String title;
  final ProjectCategory category;
  final int budget;
  final ProjectStatus status;
  final String clientId;
  final String? freelancerId;

  factory ChatProject.fromJson(Map<String, dynamic> json) => ChatProject(
        id: json['id'] as String,
        title: json['title'] as String,
        category: ProjectCategory.fromKey(json['category'] as String?),
        budget: json['budget'] as int,
        status: ProjectStatus.fromKey(json['status'] as String?),
        clientId: json['clientId'] as String,
        freelancerId: json['freelancerId'] as String?,
      );
}

class ChatRoomSummary {
  const ChatRoomSummary({
    required this.id,
    required this.project,
    required this.partner,
    required this.myRole,
    required this.lastMessageAt,
    this.lastMessage,
    this.unreadCount = 0,
  });

  final String id;
  final ChatProject project;
  final UserSummary partner;
  final String myRole;
  final DateTime lastMessageAt;
  final ChatMessage? lastMessage;
  final int unreadCount;

  factory ChatRoomSummary.fromJson(Map<String, dynamic> json) => ChatRoomSummary(
        id: json['id'] as String,
        project: ChatProject.fromJson(json['project'] as Map<String, dynamic>),
        partner: UserSummary.fromJson(json['partner'] as Map<String, dynamic>),
        myRole: json['myRole'] as String,
        lastMessageAt: _date(json['lastMessageAt']),
        lastMessage: json['lastMessage'] == null
            ? null
            : ChatMessage.fromJson(json['lastMessage'] as Map<String, dynamic>),
        unreadCount: json['unreadCount'] as int? ?? 0,
      );
}

class ChatRoomDetail {
  const ChatRoomDetail({
    required this.id,
    required this.project,
    required this.partner,
    required this.myRole,
    this.proposalPrice,
    this.proposalStatus,
    this.proposalId,
  });

  final String id;
  final ChatProject project;
  final UserSummary partner;
  final String myRole;
  final int? proposalPrice;
  final ProposalStatus? proposalStatus;
  final String? proposalId;

  bool get isClient => myRole == 'client';

  factory ChatRoomDetail.fromJson(Map<String, dynamic> json) {
    final p = json['proposal'] as Map<String, dynamic>?;
    return ChatRoomDetail(
      id: json['id'] as String,
      project: ChatProject.fromJson(json['project'] as Map<String, dynamic>),
      partner: UserSummary.fromJson(json['partner'] as Map<String, dynamic>),
      myRole: json['myRole'] as String,
      proposalPrice: p?['price'] as int?,
      proposalStatus: p == null ? null : ProposalStatus.fromKey(p['status'] as String?),
      proposalId: p?['id'] as String?,
    );
  }
}
