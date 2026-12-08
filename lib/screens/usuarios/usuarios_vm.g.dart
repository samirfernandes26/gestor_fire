// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usuarios_vm.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(UsuariosVm)
final usuariosVmProvider = UsuariosVmProvider._();

final class UsuariosVmProvider
    extends $NotifierProvider<UsuariosVm, UsuariosState> {
  UsuariosVmProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usuariosVmProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usuariosVmHash();

  @$internal
  @override
  UsuariosVm create() => UsuariosVm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UsuariosState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UsuariosState>(value),
    );
  }
}

String _$usuariosVmHash() => r'2f83b74d87f7ee60b1a4d06cda8c3b4a20ac31a3';

abstract class _$UsuariosVm extends $Notifier<UsuariosState> {
  UsuariosState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<UsuariosState, UsuariosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UsuariosState, UsuariosState>,
              UsuariosState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
