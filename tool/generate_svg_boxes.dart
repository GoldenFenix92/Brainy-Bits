import 'dart:io';

void main() {
  final dir = Directory('assets/images/game/alphabet');
  final out = File('lib/screens/games/alphabet_svg_box.dart');
  
  final buffer = StringBuffer();
  buffer.writeln("import 'dart:ui';");
  buffer.writeln();
  buffer.writeln("// Auto-generated SVG viewBox data");
  buffer.writeln("final Map<String, Rect> kAlphabetSvgBoxes = {");
  
  for (var file in dir.listSync().whereType<File>()) {
    if (!file.path.endsWith('.svg')) continue;
    final nameMatch = RegExp(r'letra_(.+?)_(mayuscula|minuscula)\.svg').firstMatch(file.path);
    if (nameMatch == null) continue;
    
    final name = nameMatch.group(1)!;
    final caseType = nameMatch.group(2)!;
    
    String letter;
    if (name == 'enie') {
      letter = caseType == 'mayuscula' ? 'Ñ' : 'ñ';
    } else {
      letter = caseType == 'mayuscula' ? name.toUpperCase() : name.toLowerCase();
    }
    
    final content = file.readAsStringSync();
    final vbMatch = RegExp(r'viewBox="([^"]+)"').firstMatch(content);
    if (vbMatch != null) {
      final parts = vbMatch.group(1)!.split(' ').map(double.parse).toList();
      if (parts.length == 4) {
        buffer.writeln("  '$letter': const Rect.fromLTWH(${parts[0]}, ${parts[1]}, ${parts[2]}, ${parts[3]}),");
      }
    }
  }
  buffer.writeln("};");
  out.writeAsStringSync(buffer.toString());
  // ignore: avoid_print
  print('Done!');
}
