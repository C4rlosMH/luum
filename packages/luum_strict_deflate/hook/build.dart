import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;
    final target = input.config.code.targetOS;
    if (target != OS.windows && target != OS.android) {
      throw UnsupportedError('Unsupported native target: $target');
    }
    const z = 'src/third_party/zlib';
    final builder = CBuilder.library(
      name: 'luum_strict_deflate',
      assetName: 'strict_deflate.dart',
      sources: const [
        'src/strict_deflate.c',
        '$z/inflate.c',
        '$z/inffast.c',
        '$z/inftrees.c',
        '$z/zutil.c',
        '$z/adler32.c',
        '$z/crc32.c',
      ],
      includes: const ['src', z],
      defines: const {'Z_PREFIX': null, 'Z_SOLO': null},
      flags: [if (target == OS.android) '-fvisibility=hidden'],
      linkModePreference: LinkModePreference.dynamic,
    );
    await builder.run(input: input, output: output);
  });
}
