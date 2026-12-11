import 'package:flutter_ics_homescreen/data/services/encrypted_phone_cache.dart';

Future<List<int>> _testKey() async => List<int>.filled(32, 17);
const testPhoneCache = EncryptedPhoneCache(keyProvider: _testKey);
