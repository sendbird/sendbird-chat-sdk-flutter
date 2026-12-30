// Copyright (c) 2026 Sendbird, Inc. All rights reserved.

import 'package:sendbird_chat_sdk/src/public/core/user/user.dart';

enum UserPayloadField {
  profileUrl,
  requireAuth,
  isActive,
  friendName,
  friendDiscoveryKey,
  metaData,
}

class UserPayloadFields {
  static final _missingFields = Expando<Set<UserPayloadField>>();

  static void record(User user, Map<String, dynamic> json) {
    _missingFields[user] = {
      if (!json.containsKey('profile_url') && !json.containsKey('image'))
        UserPayloadField.profileUrl,
      if (!json.containsKey('require_auth_for_profile_image'))
        UserPayloadField.requireAuth,
      if (json['is_active'] == null) UserPayloadField.isActive,
      if (!json.containsKey('friend_name')) UserPayloadField.friendName,
      if (!json.containsKey('friend_discovery_key'))
        UserPayloadField.friendDiscoveryKey,
      if (!json.containsKey('metadata')) UserPayloadField.metaData,
    };
  }

  static void markAssigned(User user, Iterable<UserPayloadField> fields) {
    _missingFields[user]?.removeAll(fields);
  }

  static bool carries(User user, UserPayloadField field) {
    final missing = _missingFields[user]?.contains(field) ?? false;

    switch (field) {
      case UserPayloadField.profileUrl:
        return !missing || user.profileUrl.isNotEmpty;
      case UserPayloadField.requireAuth:
        return !missing || user.requireAuth;
      case UserPayloadField.isActive:
        return user.isActive != null && (!missing || user.isActive == false);
      case UserPayloadField.friendName:
        return !missing || user.friendName.isNotEmpty;
      case UserPayloadField.friendDiscoveryKey:
        return !missing || user.friendDiscoveryKey.isNotEmpty;
      case UserPayloadField.metaData:
        return !missing || user.metaData.isNotEmpty;
    }
  }

  static List<UserPayloadField> carriedBy(
    User user,
    Iterable<UserPayloadField> fields,
  ) {
    return fields.where((field) => carries(user, field)).toList();
  }
}
