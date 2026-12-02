import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/user_profile.dart';
import '../services/healthcook_api.dart';

/// The user's round profile photo (GET /api/profile/photo), or the first letter of their name when they have none.
/// The photo is loaded once per version and kept, so moving between pages does not load it again.
class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key, required this.user, this.size = 48});

  final UserProfile? user;
  final double size;

  /// The last photo loaded or uploaded: "userId:version" and the picture.
  static ({String key, Uint8List bytes})? _kept;

  /// Keeps a photo that was just uploaded, so it shows at once without loading it again.
  static void remember(UserProfile user, Uint8List bytes) {
    if (user.photoVersion != null) _kept = (key: '${user.id}:${user.photoVersion}', bytes: bytes);
  }

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  Future<Uint8List?>? _loading;
  String? _loadingKey;

  String? get _key {
    final u = widget.user;
    return u == null || u.photoVersion == null ? null : '${u.id}:${u.photoVersion}';
  }

  Future<Uint8List?> _load(String key) async {
    final bytes = await HealthCookApi.instance.profilePhoto();
    if (bytes != null) ProfilePhoto._kept = (key: key, bytes: bytes);
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final key = _key;
    Widget child;
    if (key == null) {
      child = _initial();
    } else if (ProfilePhoto._kept?.key == key) {
      child = _image(ProfilePhoto._kept!.bytes);
    } else {
      if (_loadingKey != key) {
        _loadingKey = key;
        _loading = _load(key);
      }
      child = FutureBuilder<Uint8List?>(
        future: _loading,
        builder: (context, snap) => snap.data != null ? _image(snap.data!) : _initial(),
      );
    }
    return SizedBox(width: widget.size, height: widget.size, child: ClipOval(child: child));
  }

  Widget _image(Uint8List bytes) => Image.memory(
        bytes,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => _initial(),
      );

  Widget _initial() {
    final name = widget.user?.fullName.trim() ?? '';
    return Container(
      color: kMint,
      alignment: Alignment.center,
      child: name.isEmpty
          ? Icon(Icons.person, size: widget.size * 0.55, color: kGreenText)
          : Text(name[0].toUpperCase(),
              style: TextStyle(fontSize: widget.size * 0.42, fontWeight: FontWeight.w700, color: kGreenText)),
    );
  }
}
