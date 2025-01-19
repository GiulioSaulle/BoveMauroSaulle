/*
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

//logic for joining a meeting
Future<void> joinMeeting(String roomName, String email, String user) async {
  try {
    //configure room
    final options = JitsiMeetConferenceOptions(room: roomName,
        configOverrides: {
          "startWithAudioMuted": false,
          "startWithVideoMuted": false,
          "subject" : "Interview call",
        },
        featureFlags: {
          "unsaferoomwarning.enabled": false
        },
        userInfo: JitsiMeetUserInfo(
            displayName: user,
            email: email
        ));

    //start call
    await JitsiMeet().join(options);

    print("Joined meeting: $roomName");
  } catch (error) {
    print("Error: $error");
  }
}

 */
