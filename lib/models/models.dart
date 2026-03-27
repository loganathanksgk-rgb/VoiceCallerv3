// lib/models/models.dart

class ContactGroup {
  final int? id;
  final String name;
  final int colorIndex;
  final int createdAt;

  ContactGroup({
    this.id,
    required this.name,
    this.colorIndex = 0,
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  ContactGroup copyWith({int? id, String? name, int? colorIndex}) =>
      ContactGroup(
        id: id ?? this.id,
        name: name ?? this.name,
        colorIndex: colorIndex ?? this.colorIndex,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'colorIndex': colorIndex,
        'createdAt': createdAt,
      };

  factory ContactGroup.fromMap(Map<String, dynamic> m) => ContactGroup(
        id: m['id'],
        name: m['name'],
        colorIndex: m['colorIndex'] ?? 0,
        createdAt: m['createdAt'],
      );
}

class GroupContact {
  final int? id;
  final int groupId;
  final String contactName;
  final String phoneNumber;

  GroupContact({
    this.id,
    required this.groupId,
    required this.contactName,
    required this.phoneNumber,
  });

  GroupContact copyWith({int? groupId}) =>
      GroupContact(id: id, groupId: groupId ?? this.groupId, contactName: contactName, phoneNumber: phoneNumber);

  Map<String, dynamic> toMap() => {
        'id': id,
        'groupId': groupId,
        'contactName': contactName,
        'phoneNumber': phoneNumber,
      };

  factory GroupContact.fromMap(Map<String, dynamic> m) => GroupContact(
        id: m['id'],
        groupId: m['groupId'],
        contactName: m['contactName'],
        phoneNumber: m['phoneNumber'],
      );
}

class VoiceNote {
  final int? id;
  final String name;
  final String filePath;
  final int durationMs;
  final int createdAt;

  VoiceNote({
    this.id,
    required this.name,
    required this.filePath,
    this.durationMs = 0,
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  String get durationFormatted {
    final s = durationMs ~/ 1000;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  }

  VoiceNote copyWith({String? name, int? durationMs}) =>
      VoiceNote(id: id, name: name ?? this.name, filePath: filePath, durationMs: durationMs ?? this.durationMs, createdAt: createdAt);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'filePath': filePath,
        'durationMs': durationMs,
        'createdAt': createdAt,
      };

  factory VoiceNote.fromMap(Map<String, dynamic> m) => VoiceNote(
        id: m['id'],
        name: m['name'],
        filePath: m['filePath'],
        durationMs: m['durationMs'] ?? 0,
        createdAt: m['createdAt'],
      );
}

class Campaign {
  final int? id;
  final String name;
  final int groupId;
  final String groupName;
  final int voiceNoteId;
  final String voiceNoteName;
  final int scheduledAt;
  final int callIntervalSec;
  final int maxRetries;
  final int retryDelayMin;
  final int totalContacts;
  final int calledCount;
  final int attendedCount;
  final String status; // PENDING, RUNNING, DONE, CANCELLED
  final int createdAt;

  Campaign({
    this.id,
    required this.name,
    required this.groupId,
    required this.groupName,
    required this.voiceNoteId,
    required this.voiceNoteName,
    required this.scheduledAt,
    this.callIntervalSec = 8,
    this.maxRetries = 3,
    this.retryDelayMin = 30,
    this.totalContacts = 0,
    this.calledCount = 0,
    this.attendedCount = 0,
    this.status = 'PENDING',
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  Campaign copyWith({int? calledCount, int? attendedCount, String? status, int? totalContacts}) =>
      Campaign(
        id: id, name: name, groupId: groupId, groupName: groupName,
        voiceNoteId: voiceNoteId, voiceNoteName: voiceNoteName,
        scheduledAt: scheduledAt, callIntervalSec: callIntervalSec,
        maxRetries: maxRetries, retryDelayMin: retryDelayMin,
        totalContacts: totalContacts ?? this.totalContacts,
        calledCount: calledCount ?? this.calledCount,
        attendedCount: attendedCount ?? this.attendedCount,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id, 'name': name, 'groupId': groupId, 'groupName': groupName,
        'voiceNoteId': voiceNoteId, 'voiceNoteName': voiceNoteName,
        'scheduledAt': scheduledAt, 'callIntervalSec': callIntervalSec,
        'maxRetries': maxRetries, 'retryDelayMin': retryDelayMin,
        'totalContacts': totalContacts, 'calledCount': calledCount,
        'attendedCount': attendedCount, 'status': status, 'createdAt': createdAt,
      };

  factory Campaign.fromMap(Map<String, dynamic> m) => Campaign(
        id: m['id'], name: m['name'], groupId: m['groupId'], groupName: m['groupName'],
        voiceNoteId: m['voiceNoteId'], voiceNoteName: m['voiceNoteName'],
        scheduledAt: m['scheduledAt'], callIntervalSec: m['callIntervalSec'] ?? 8,
        maxRetries: m['maxRetries'] ?? 3, retryDelayMin: m['retryDelayMin'] ?? 30,
        totalContacts: m['totalContacts'] ?? 0, calledCount: m['calledCount'] ?? 0,
        attendedCount: m['attendedCount'] ?? 0, status: m['status'] ?? 'PENDING',
        createdAt: m['createdAt'],
      );
}

class CallLog {
  final int? id;
  final int campaignId;
  final String campaignName;
  final String contactName;
  final String phoneNumber;
  final String groupName;
  final String callStatus; // ANSWERED, NO_ANSWER, BUSY, FAILED
  final int durationSec;
  final int messageDurationSec;
  final int messagePlayedPct;
  final int attemptNumber;
  final bool isAttended;
  final bool isFullListen;
  final int calledAt;

  CallLog({
    this.id,
    required this.campaignId,
    required this.campaignName,
    required this.contactName,
    required this.phoneNumber,
    required this.groupName,
    required this.callStatus,
    this.durationSec = 0,
    this.messageDurationSec = 0,
    this.messagePlayedPct = 0,
    this.attemptNumber = 1,
    this.isAttended = false,
    this.isFullListen = false,
    int? calledAt,
  }) : calledAt = calledAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
        'id': id, 'campaignId': campaignId, 'campaignName': campaignName,
        'contactName': contactName, 'phoneNumber': phoneNumber, 'groupName': groupName,
        'callStatus': callStatus, 'durationSec': durationSec,
        'messageDurationSec': messageDurationSec, 'messagePlayedPct': messagePlayedPct,
        'attemptNumber': attemptNumber, 'isAttended': isAttended ? 1 : 0,
        'isFullListen': isFullListen ? 1 : 0, 'calledAt': calledAt,
      };

  factory CallLog.fromMap(Map<String, dynamic> m) => CallLog(
        id: m['id'], campaignId: m['campaignId'], campaignName: m['campaignName'],
        contactName: m['contactName'], phoneNumber: m['phoneNumber'], groupName: m['groupName'],
        callStatus: m['callStatus'], durationSec: m['durationSec'] ?? 0,
        messageDurationSec: m['messageDurationSec'] ?? 0, messagePlayedPct: m['messagePlayedPct'] ?? 0,
        attemptNumber: m['attemptNumber'] ?? 1, isAttended: m['isAttended'] == 1,
        isFullListen: m['isFullListen'] == 1, calledAt: m['calledAt'],
      );
}
