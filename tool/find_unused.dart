import 'dart:io';
import 'package:brainybits/utils/app_assets.dart';
import 'package:brainybits/utils/svg_references.dart';

void main() {
  List<String> unused = [];
  for (var path in AppAssets.allAssets) {
    if (!path.endsWith('.svg')) continue;
    final refs = svgReferences[path] ?? [];
    if (refs.isEmpty) {
      unused.add(path);
    }
  }
  stdout.writeln('Unused SVGs (\${unused.length}):');
  unused.forEach(stdout.writeln);
}
