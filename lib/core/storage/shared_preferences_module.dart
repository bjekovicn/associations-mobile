import 'package:uuid/uuid.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class SharedPreferencesModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}

@lazySingleton
class SharedPreferencesService {
  final SharedPreferences _prefs;

  late bool _useTilt;
  late String _userUuid;

  SharedPreferencesService(this._prefs);

  Future<void> init() async {
    if (!_prefs.containsKey('uuid')) {
      await _prefs.setString('uuid', const Uuid().v4());
    }
    if (!_prefs.containsKey('tilt')) {
      await _prefs.setBool('tilt', true);
    }

    _userUuid = _prefs.getString('uuid')!;
    _useTilt = _prefs.getBool('tilt')!;
  }

  String get userUuid => _userUuid;
  bool get useTilt => _useTilt;

  Future<void> setTilt(bool value) async {
    _useTilt = value;
    await _prefs.setBool('tilt', value);
  }
}
