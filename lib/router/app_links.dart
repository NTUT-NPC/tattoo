import 'package:tattoo/router/deep_link_handler.dart';

abstract final class AppLinks {
  static const campusMapPath = '/campus-map';
  static const campusMapSpaceParameter = 'space';

  static Uri campusMapSpace(String id) => Uri.https(
    appLinkHost,
    campusMapPath,
    {campusMapSpaceParameter: id},
  );
}
