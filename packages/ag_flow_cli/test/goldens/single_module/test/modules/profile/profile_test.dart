import 'package:ag_flow/ag_flow.dart';
import 'package:ag_flow/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample_app/modules/profile/controllers/profile_controller.dart';
import 'package:sample_app/modules/profile/repos/profile_repo.dart';
import 'package:sample_app/modules/profile/services/profile_service.dart';

/// A Service that counts each load and then fails, so the Repo and the
/// Controller are tested without a network or real endpoints. Once the
/// Service points at real endpoints, test it against an
/// [AgFakeApiProvider] too.
class _FakeService extends ProfileService {
  _FakeService() : super(AgFakeApiProvider());

  int loads = 0;

  @override
  Future<dynamic> retrieve() async {
    loads++;
    throw const AgApiException(
      message: 'offline',
      type: AgApiErrorType.connection,
    );
  }
}

void main() {
  late _FakeService service;
  late ProfileController controller;

  setUp(() {
    resetAgFlow();
    service = _FakeService();
    controller = ProfileController(ProfileRepo(service));
    addTearDown(controller.dispose);
  });

  test('the Controller loads through the Repo', () async {
    await controller.loadInitial();
    expect(service.loads, 1);
  });

  test(
    'a network error reaches the Controller as AgRepoErrorKind.network',
    () async {
      await controller.loadInitial();
      expect(
        controller.state,
        isA<AgPageError<dynamic>>().having(
          (s) => s.error,
          'error',
          isA<AgRepoException>().having(
            (e) => e.kind,
            'kind',
            AgRepoErrorKind.network,
          ),
        ),
      );
    },
  );
}
