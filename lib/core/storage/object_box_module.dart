import 'package:associations/objectbox.g.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

@module
abstract class ObjectBoxModule {
  @lazySingleton
  @preResolve
  Future<Store> get store async {
    final dir = await getApplicationDocumentsDirectory();
    final store = await openStore(
      directory: p.join(dir.path, 'objectbox'),
    );
    return store;
  }
}
