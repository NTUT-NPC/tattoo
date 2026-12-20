import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tattoo/utils/http.dart';

void main() {
  test('sends only valid cookies in scope across redirects', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requests = <(String, String?)>[];
    server.listen((request) async {
      requests.add((
        request.uri.path,
        request.headers.value(HttpHeaders.cookieHeader),
      ));
      final response = request.response;
      switch (request.uri.path) {
        case '/start':
          response.headers.add(
            HttpHeaders.setCookieHeader,
            'invalid name=bad; Path=/private',
          );
          response.headers.add(
            HttpHeaders.setCookieHeader,
            'session=valid; Path=/private',
          );
          response.statusCode = HttpStatus.found;
          response.headers.set(HttpHeaders.locationHeader, '/private');
        case '/private':
          response.statusCode = HttpStatus.found;
          response.headers.set(HttpHeaders.locationHeader, '/public');
      }
      await response.close();
    });

    final origin = 'http://${server.address.address}:${server.port}';
    final dio = createDio()
      ..interceptors.removeWhere(
        (interceptor) => interceptor is HttpsInterceptor,
      )
      ..interceptors.insert(0, InvalidCookieFilter());
    addTearDown(() => dio.close(force: true));
    final publicDio = createDio(useCookies: false)
      ..interceptors.removeWhere(
        (interceptor) => interceptor is HttpsInterceptor,
      );
    addTearDown(() => publicDio.close(force: true));

    final response = await dio.get<void>('$origin/start');
    expect(response.statusCode, HttpStatus.ok);
    await publicDio.get<void>('$origin/private');
    expect(requests, [
      ('/start', null),
      ('/private', 'session=valid'),
      ('/public', null),
      ('/private', null),
      ('/public', null),
    ]);
  });
}
