import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/router/app_links.dart';
import 'package:tattoo/router/app_router.dart';

const _host = String.fromEnvironment(
  'EXPECTED_LINK_HOST',
  defaultValue: 'tattoo.ntut.app',
);

void main() {
  testWidgets('a cold map link resumes after login and is consumed once', (
    tester,
  ) async {
    final link = Uri.parse('https://$_host/campus-map?roomId=A1T_2F.1');
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = link.toString();
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = createAppRouter(
      initialLocation: AppRoutes.intro,
      landingLocation: AppRoutes.home,
      container: container,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    Future<Uri> destination(RouteInformation route) async {
      final match = await router.routeInformationParser
          .parseRouteInformationWithDependencies(route, context);
      expect(match.isError, isFalse);
      return match.uri;
    }

    expect(
      (await destination(router.routeInformationProvider.value)).path,
      AppRoutes.login,
    );
    container.read(sessionProvider.notifier).create();
    final home = RouteInformation(uri: Uri(path: AppRoutes.home));
    expect(await destination(home), link);
    expect(await destination(home), home.uri);

    final newerLink = AppLinks.campusMapSpace('A1T_1F.1');
    expect(newerLink.toString(), 'https://$_host/campus-map?roomId=A1T_1F.1');
    expect(await destination(RouteInformation(uri: newerLink)), newerLink);
    final wrongHost = _host == 'tat.ntut.app'
        ? 'tattoo.ntut.app'
        : 'tat.ntut.app';
    expect(
      await destination(
        RouteInformation(uri: newerLink.replace(host: wrongHost)),
      ),
      home.uri,
    );
    expect(
      await destination(
        RouteInformation(uri: newerLink.replace(path: AppRoutes.profile)),
      ),
      home.uri,
    );
  });
}
