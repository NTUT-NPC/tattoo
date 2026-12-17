import 'package:tattoo/router/deep_link_handler.dart';

abstract final class AppLinks {
  static const campusMapPath = '/campus-map';
  static const campusMapSpaceParameter = 'roomId';

  // link format https://tat.ntut.app/campus-map?roomId=A1T_2F.1
  // it will open in specific room in map if the roomId is valid, otherwise it will open in the campus map page
  static Uri campusMapSpace(String id) => Uri.https(
    appLinkHost,
    campusMapPath,
    {campusMapSpaceParameter: id},
  );
}
