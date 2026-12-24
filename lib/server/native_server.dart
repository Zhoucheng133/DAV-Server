import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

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
  static final _dynamicLib =
      DynamicLibrary.open(Platform.isMacOS ? 'server.dylib' : 'server.dll');

  @override
  Future<void> start(String directory, int port, Access access) =>
      Isolate.run(() {
        final start = _dynamicLib
            .lookupFunction<_StartNative, _Start>('StartServerWithOptions');
        final free = _dynamicLib.lookupFunction<Void Function(Pointer<Utf8>),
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
        _dynamicLib
            .lookupFunction<Void Function(), void Function()>('StopServer')();
      });
}
