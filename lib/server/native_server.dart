import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

import 'access.dart';

abstract interface class DavServer {
  Future<void> start(String directory, int port, Access access);
  Future<void> stop();
}

typedef _StartNative = Pointer<Utf8> Function(
    Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Int32);
typedef _Start = Pointer<Utf8> Function(
    Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, int);

class NativeServer implements DavServer {
  NativeServer({String? libraryPath}) : _path = libraryPath ?? _bundledPath();

  final String _path;

  static String _bundledPath() {
    final bin = p.dirname(Platform.resolvedExecutable);
    if (Platform.isMacOS) {
      return p.normalize(p.join(bin, '..', 'Frameworks', 'server.dylib'));
    }
    if (Platform.isWindows) return p.join(bin, 'server.dll');
    return p.join(bin, 'lib', 'server.so');
  }

  @override
  Future<void> start(String directory, int port, Access access) =>
      Isolate.run(() {
        final lib = DynamicLibrary.open(_path);
        final start =
            lib.lookupFunction<_StartNative, _Start>('StartServerWithOptions');
        final free = lib.lookupFunction<Void Function(Pointer<Utf8>),
            void Function(Pointer<Utf8>)>('FreeServerError');
        using((arena) {
          final error = start(
            port.toString().toNativeUtf8(allocator: arena),
            directory.toNativeUtf8(allocator: arena),
            access.usersJson.toNativeUtf8(allocator: arena),
            // The native flag overrides every account, so use it only for guests.
            access.anonymous && access.anonymousReadOnly ? 1 : 0,
          );
          if (error != nullptr) {
            arena.using(error, free);
            throw Exception(error.toDartString());
          }
        });
      });

  @override
  Future<void> stop() => Isolate.run(() {
        final lib = DynamicLibrary.open(_path);
        lib.lookupFunction<Void Function(), void Function()>('StopServer')();
      });
}
