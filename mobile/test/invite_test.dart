import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/api/households_api.dart';

void main() {
  group('Invite.parse', () {
    test('accepts a scanned QR payload', () {
      expect(Invite.parse('survcam:invite:ABCD2345'), 'ABCD2345');
    });

    test('accepts a hand-typed code, as displayed or sloppily', () {
      expect(Invite.parse('ABCD-2345'), 'ABCD2345');
      expect(Invite.parse(' abcd 2345 '), 'ABCD2345');
    });

    test('rejects anything that is not an 8-character code', () {
      expect(Invite.parse('https://example.com'), isNull);
      expect(Invite.parse('ABC'), isNull);
      expect(Invite.parse('survcam:invite:'), isNull);
    });

    test('round-trips through the QR payload', () {
      final invite = Invite(code: 'XYZW6789', role: 'viewer', expiresAt: DateTime(2030));
      expect(Invite.parse(invite.qrPayload), 'XYZW6789');
    });
  });
}
