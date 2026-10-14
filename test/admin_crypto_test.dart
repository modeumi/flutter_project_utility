import 'package:flutter_test/flutter_test.dart';
import 'package:utility/admin_crypto.dart';

// 테스트 전용 키 한 쌍 — 실제 관리자 키가 아니다
const String _testPublicKey = '''-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEApOCEqXYZSP/W3tPHUWs0
yOIpA6SjnvMqNdYC9VHg6S1dEJOpRxQw3pAVsWxXR3dVLEJGXae8UQjATOXVPGXF
LBUloeo99hy4kP1Zz2KJWf3oq3+1Zi4rOzupgd2OQECxBCALUt1a1fG5BnxkI9kf
kxIIF+YkZPRWH07Jr7tuRPKb5ptysVvvdxuHc9LtWcYV3ABC5WQPBLSByHmhmGqJ
b1FwyZy+feSnBozYKt4+88vyuSDYsIXNGtlq7gCzSEgPnDNBAddmRSdmBlH1bkxP
PVX4L/Uz/xfiOyT56PxM4Mst5SqLrrnw7pKHrf7PigwqzrDrZLqPK3PBAqsEZpj3
fwIDAQAB
-----END PUBLIC KEY-----''';
const String _testPrivateBody = 'MIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCk4ISpdhlI/9be08dRazTI4ikDpKOe8yo11gL1UeDpLV0Qk6lHFDDekBWxbFdHd1UsQkZdp7xRCMBM5dU8ZcUsFSWh6j32HLiQ/VnPYolZ/eirf7VmLis7O6mB3Y5AQLEEIAtS3VrV8bkGfGQj2R+TEggX5iRk9FYfTsmvu25E8pvmm3KxW+93G4dz0u1ZxhXcAELlZA8EtIHIeaGYaolvUXDJnL595KcGjNgq3j7zy/K5INiwhc0a2WruALNISA+cM0EB12ZFJ2YGUfVuTE89Vfgv9TP/F+I7JPno/Ezgyy3lKouuufDukoet/s+KDCrOsOtkuo8rc8ECqwRmmPd/AgMBAAECggEAUVukusZW9cmg6rWQDiIbmuDWokCUqLOO6Z/gN9OeaxGCcdKbXkKdVsW8np86dj5xXfSaKk7Bwy7RTWDAFxyU7grFVh9zUcWcYZdSwN37rtd2/2F2TqSLmp/3JekA7728W6/ARrSJxTaROZ0aAQJ77SOhsMFUxig3cx16smeHoydVZEj96yfKqbsRC/5Asnty3+O9zJZu4BfXzFQ9kf2MObzRa8DoIfJtrtBOyBK7xQnES+KzKmTHc8FnHTL7+Fr0VuHMY25fxuQo2pP73FZQOfXIc67WzTcJkctGopZ1C96L4OwLmP4Ak8qM9iRaDfhxYl4XKWEso7iXgI5J12EzMQKBgQDTl0xG8sE/KWZ8IfNRJXcGNwrhxb5Xfadb0+atzsQ8mozwe0flLKLULslrONzZMMOG9aJkQZdro9liSQzoPFWclV2KfDhpDPfiYVSnBxSq9vaE/xCvrgrp3Ht+UZl6GZICf2iyAWBc5p1xfpIqIWT4phHHPZmZn6Vz8u+Mf2LjGQKBgQDHe0vUIq6vsJsMpC7gfbTDzBM/237WSxzStTiK+efL6h/+opaV3XqqFrBXzF45MBjiRV/Dd6Gmm6s4pqVFic5s5qGA/8bgfV2ASD7LAjK4qCMYFJkamJ0j/zfoEz/GCd9c6MMSvIMyYRWLdxxHqdCYMv72PlID7DLnzAsFvT9aVwKBgDrWZ6+S8YnOyWDbT/3QnThtNelyQ2uw1UkDs7HBPXBcybRVk7h2oRC/seLO/RqoJLbytyWJ18Fm3pwmFCDAJk5Uep53zHfp00RwLEoF/glMg2CYTNuNWhuN5AlMR5Fcau2m4EYfe9xZhI5608pDXwCFrYvp5TyC2E9VzqcTBTyBAoGAKE8e3IgBmpjqS9ylaFGehG4peZ7l+3GEKoPaICMtlsQBoRfDrBbsIZCiI6u1YoL4lEiGeF4lOSB9sd3iybF2GAVmn0WQL27FxRVUMvuHuk6ngMcwxPIP1uVMq8Wv/lmiXAjg2lljfXumud7gxQ5oi0jKwoGHWymQg8x0cb1zHtMCgYA57jZ7hrYzdtYKfuFF3S6G8Q7q4Zk/uQX/Jxod7fSj20bKyb+Y7KGH09Ar/fGzRo6kzf3ZnFXOZpqHMNlboKQ7uB3R8JmSf83UHzByb6tjfFJyNIyPw0pmbG90iYP99Hs8Jno29FH0fXG4ECcsiw9oSKz20R5i8sYzabW6rGMHfQ==';

void main() {
  test('공개키로 잠근 값은 개인키로 원래대로 풀린다', () {
    for (final value in ['42012008', 'pa\$\$w0rd!', '한글비번123']) {
      final locked = encryptForAdmin(value, _testPublicKey);
      expect(locked.startsWith(adminCryptPrefix), isTrue);
      expect(decryptForAdmin(locked, _testPrivateBody), value);
    }
  });

  test('같은 값도 매번 다르게 잠긴다', () {
    expect(encryptForAdmin('1234', _testPublicKey), isNot(encryptForAdmin('1234', _testPublicKey)));
  });

  test('빈 값은 빈 값', () {
    expect(encryptForAdmin('', _testPublicKey), '');
    expect(decryptForAdmin('', _testPrivateBody), '');
  });

  test('너무 긴 값은 잘라서라도 잠근다', () {
    final value = '가' * 100; // 300바이트
    final opened = decryptForAdmin(encryptForAdmin(value, _testPublicKey), _testPrivateBody);
    expect(value.startsWith(opened), isTrue);
    expect(opened.length, 63);
  });

  test('깨진 값은 예외 없이 실패 표시', () {
    expect(decryptForAdmin('${adminCryptPrefix}abcd', _testPrivateBody), '(복호화 실패)');
  });

  test('개인키가 없으면 풀지 않는다', () {
    expect(decryptForAdmin(encryptForAdmin('1234', _testPublicKey), null), '(개인키 없음)');
  });
}
