import 'dart:io';

void main() {
  final appAssetsFile = File('lib/utils/app_assets.dart');
  if (!appAssetsFile.existsSync()) {
    stdout.writeln('app_assets.dart not found!');
    return;
  }
  
  // 1. Parse AppAssets to map asset path -> variable name
  final appAssetsContent = appAssetsFile.readAsStringSync();
  final Map<String, String> pathToVarMap = {}; 
  
  final regex = RegExp(r"static const String\s+(\w+)\s*=\s*'([^']+)'");
  for (final match in regex.allMatches(appAssetsContent)) {
    final varName = match.group(1)!;
    final valStr = match.group(2)!;
    pathToVarMap[valStr] = varName;
  }

  // 2. Scan all .dart files in lib
  final libDir = Directory('lib');
  final dartFiles = libDir.listSync(recursive: true)
      .whereType<File>()
      .where((f) =>
          f.path.endsWith('.dart') &&
          !f.path.contains('svg_references.dart') &&
          !f.path.contains('app_assets.dart'))
      .toList();
      
  Map<String, List<String>> references = {};

  for (var file in dartFiles) {
    final lines = file.readAsLinesSync();
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      
      for (var entry in pathToVarMap.entries) {
        final path = entry.key;
        final varName = entry.value;
        
        bool found = false;
        if (line.contains('AppAssets.$varName')) found = true;
        if (line.contains(path)) found = true; // raw string usage
        
        if (found) {
          references.putIfAbsent(path, () => []);
          // Use relative path for cleaner output
          String relPath = file.path.replaceAll('\\', '/');
          references[path]!.add('$relPath:${i + 1}');
        }
      }
    }
  }

  // 3. Generate dart file
  final out = StringBuffer();
  out.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND');
  out.writeln('const Map<String, List<String>> svgReferences = {');
  
  references.forEach((path, refs) {
    out.writeln("  '$path': [");
    for (var ref in refs) {
      out.writeln("    '$ref',");
    }
    out.writeln("  ],");
  });
  
  out.writeln('};');
  
  File('lib/utils/svg_references.dart').writeAsStringSync(out.toString());
  stdout.writeln(
      'Generated lib/utils/svg_references.dart with ${references.length} mapped SVGs');
}
