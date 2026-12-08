import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class PreviewPerson {
  const PreviewPerson(this.id, this.name, this.username);

  final String id;
  final String name;
  final String username;
}

const previewPeople = [
  PreviewPerson('maya', 'Maya Cruz', '@maya'),
  PreviewPerson('leo', 'Leo Santos', '@leo'),
  PreviewPerson('nina', 'Nina Reyes', '@nina'),
];

class SocialData {
  const SocialData({
    this.friends = const [],
    this.sentRequests = const [],
    this.receivedRequests = const [],
    this.sentInvites = const [],
    this.demoInvite = false,
    this.demoInviteAccepted = false,
  });

  final List<String> friends;
  final List<String> sentRequests;
  final List<String> receivedRequests;
  final List<String> sentInvites;
  final bool demoInvite;
  final bool demoInviteAccepted;

  SocialData copyWith({
    List<String>? friends,
    List<String>? sentRequests,
    List<String>? receivedRequests,
    List<String>? sentInvites,
    bool? demoInvite,
    bool? demoInviteAccepted,
  }) => SocialData(
    friends: friends ?? this.friends,
    sentRequests: sentRequests ?? this.sentRequests,
    receivedRequests: receivedRequests ?? this.receivedRequests,
    sentInvites: sentInvites ?? this.sentInvites,
    demoInvite: demoInvite ?? this.demoInvite,
    demoInviteAccepted: demoInviteAccepted ?? this.demoInviteAccepted,
  );

  Map<String, Object> toJson() => {
    'friends': friends,
    'sentRequests': sentRequests,
    'receivedRequests': receivedRequests,
    'sentInvites': sentInvites,
    'demoInvite': demoInvite,
    'demoInviteAccepted': demoInviteAccepted,
  };

  factory SocialData.fromJson(Map<String, dynamic> json) => SocialData(
    friends: (json['friends'] as List<dynamic>? ?? []).cast<String>(),
    sentRequests: (json['sentRequests'] as List<dynamic>? ?? []).cast<String>(),
    receivedRequests: (json['receivedRequests'] as List<dynamic>? ?? [])
        .cast<String>(),
    sentInvites: (json['sentInvites'] as List<dynamic>? ?? []).cast<String>(),
    demoInvite: json['demoInvite'] as bool? ?? false,
    demoInviteAccepted: json['demoInviteAccepted'] as bool? ?? false,
  );
}

abstract class SocialStore {
  Future<SocialData> load();
  Future<void> save(SocialData data);
}

class FileSocialStore implements SocialStore {
  const FileSocialStore({this.directory});

  final Directory? directory;

  Future<File> _file() async {
    final folder = directory ?? await getApplicationDocumentsDirectory();
    return File(
      '${folder.path}${Platform.pathSeparator}tripcircle_social_demo.json',
    );
  }

  @override
  Future<SocialData> load() async {
    final file = await _file();
    if (!await file.exists()) return const SocialData();
    return SocialData.fromJson(
      jsonDecode(await file.readAsString()) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> save(SocialData data) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(data.toJson()), flush: true);
  }
}
