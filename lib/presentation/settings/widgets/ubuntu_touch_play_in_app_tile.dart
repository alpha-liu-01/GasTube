import 'package:flutter/material.dart';
import 'package:fluxtube/core/constants.dart';
import 'package:fluxtube/core/player/global_player_controller.dart';
import 'package:fluxtube/core/ubuntu_touch.dart';
import 'package:fluxtube/core/ubuntu_touch_content_hub.dart';
import 'package:fluxtube/generated/l10n.dart';

/// Switch between the system player's own window and the in-app player.
///
/// Off (default): Ubuntu Touch hands each video to the system player.
/// On: the video plays inside the app, as it did before that handoff.
/// Desktop builds do not show the row.
class UbuntuTouchPlayInAppTile extends StatefulWidget {
  const UbuntuTouchPlayInAppTile({super.key});

  @override
  State<UbuntuTouchPlayInAppTile> createState() =>
      _UbuntuTouchPlayInAppTileState();
}

class _UbuntuTouchPlayInAppTileState extends State<UbuntuTouchPlayInAppTile> {
  var _enabled = false;

  @override
  void initState() {
    super.initState();
    if (!UbuntuTouch.enabled) return;
    ubuntuTouchPlayInApp().then((enabled) {
      if (!mounted) return;
      setState(() => _enabled = enabled);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!UbuntuTouch.enabled) return const SizedBox.shrink();
    final locals = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        kHeightBox15,
        ListTile(
          title: Text(
            locals.ubuntuTouchPlayInApp,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(locals.ubuntuTouchPlayInAppDescription),
          leading: const Icon(Icons.play_circle_outline),
          trailing: Switch(
            value: _enabled,
            onChanged: (enabled) async {
              setState(() => _enabled = enabled);
              await setUbuntuTouchPlayInApp(enabled);
              // A video already handed to the system player keeps a
              // placeholder on screen. Drop it so the next open follows
              // the new choice.
              if (enabled) GlobalPlayerController().clearSystemPlayerHandoff();
            },
          ),
        ),
      ],
    );
  }
}
