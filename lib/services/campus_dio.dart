import 'package:riverpod/riverpod.dart';
import 'package:tattoo/services/campus_tunnel_service.dart';
import 'package:tattoo/utils/http.dart';

typedef CampusDioFactory = Dio Function({bool useCookies});

/// Separate clients share one routing policy without sharing Dio options.
final campusDioFactoryProvider = Provider<CampusDioFactory>((ref) {
  final tunnel = ref.watch(campusTunnelServiceProvider);
  return ({bool useCookies = true}) {
    final dio = createDio(useCookies: useCookies);
    tunnel?.attach(dio);
    return dio;
  };
});
