import 'package:flutter/material.dart';
import '../core/theme.dart';

/// A picture from app/assets/images/.
/// If the file is not there yet, a grey box with the expected file name is shown,
/// so you can see which picture to add.
class AppImage extends StatelessWidget {
  const AppImage(this.path, {super.key, this.width, this.height, this.fit = BoxFit.cover});

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: kStepInactive,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(4),
        child: Text(
          path.split('/').last,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, color: kTextGrey),
        ),
      ),
    );
  }
}
