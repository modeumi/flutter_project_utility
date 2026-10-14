import 'dart:convert';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:pointycastle/asymmetric/api.dart';

import 'package:utility/crypto.dart';

// 관리자만 풀 수 있는 암호화 (RSA 공개키 방식)
//
// 앱은 공개키로 잠그기만 하고, 푸는 개인키는 관리앱(app_management)에만 있다.
// 공개키는 앱을 뜯어 꺼내도 잠그는 것밖에 못 하므로 코드에 그대로 둔다.
// 이 방식으로 잠근 값은 앞에 'v2:' 를 붙여 기존 대칭키(cryption) 값과 구분한다.

const String adminCryptPrefix = 'v2:';

const String _adminPublicKey = '''-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAs1cp6izWfj7aOjkacduP
ioOyDjcc4ndO7XNBUagXfj4/1wCkZQKupd8c0BPAeqzPnOfBgeWZICOHnMjD7d7e
x6R/f+whxkmAZk9GaVxey/bmbq/gcEpQx1nrVo1eJ0PMynGua57Z89pvlSTGQS8e
8KRrDl35h0B/VpCH7+K0uNH3wTLDeIs0G3+ctjwfh68nV0LsiPjf3IaGr0+P5Apv
nMsmWCtay/7DecFdB7hQlF+T+7HLih1d4aQSkzV1otG0nh1PvD3VbXgj2bI+LCXc
xb0ZbIyG1WfOEmtRnLxZQGL6jn4TgoVGOBopw3Rs0xdol+ApmN4LIM2pVra8qu6+
4QIDAQAB
-----END PUBLIC KEY-----''';

/// RSA-2048 OAEP(SHA-256) 한 번에 잠글 수 있는 최대 길이 (256 - 2*32 - 2)
const int _maxBytes = 190;

/// 관리자만 풀 수 있게 잠근다. 같은 값도 매번 다른 결과가 나온다.
String encryptForAdmin(String value, [String publicKeyPem = _adminPublicKey]) {
  if (value.isEmpty) return '';
  // 아이디·비밀번호·이름 같은 짧은 값만 다룬다. 넘치면 잘라서 잠근다(대응용 확인에는 충분)
  String plain = value;
  while (utf8.encode(plain).length > _maxBytes) {
    plain = plain.substring(0, plain.length - 1);
  }
  final RSAPublicKey key = encrypt.RSAKeyParser().parse(publicKeyPem) as RSAPublicKey;
  final encrypter = encrypt.Encrypter(encrypt.RSA(publicKey: key, encoding: encrypt.RSAEncoding.OAEP, digest: encrypt.RSADigest.SHA256));
  return '$adminCryptPrefix${encrypter.encrypt(plain).base64}';
}

/// 관리앱 전용. 'v2:' 값은 개인키로, 그 외는 기존 대칭키(cryption)로 푼다.
/// [privateKeyBody] 는 PKCS#8 개인키 PEM 의 본문(BEGIN/END 줄을 뺀 base64).
String decryptForAdmin(String value, String? privateKeyBody) {
  if (value.isEmpty) return '';
  if (!value.startsWith(adminCryptPrefix)) return cryption(false, value);
  if (privateKeyBody == null || privateKeyBody.isEmpty) return '(개인키 없음)';
  try {
    final String pem = '-----BEGIN PRIVATE KEY-----\n$privateKeyBody\n-----END PRIVATE KEY-----';
    final RSAPrivateKey key = encrypt.RSAKeyParser().parse(pem) as RSAPrivateKey;
    final encrypter = encrypt.Encrypter(encrypt.RSA(privateKey: key, encoding: encrypt.RSAEncoding.OAEP, digest: encrypt.RSADigest.SHA256));
    return encrypter.decrypt64(value.substring(adminCryptPrefix.length));
  } catch (_) {
    // 키가 바뀌었거나 값이 깨진 기록 하나 때문에 목록 전체가 안 뜨면 안 된다
    return '(복호화 실패)';
  }
}
