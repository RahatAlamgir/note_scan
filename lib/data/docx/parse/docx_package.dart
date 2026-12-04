import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';


/// A relationship of a part (picture, header, hyperlink ...).
class DocxRel {
  const DocxRel(this.type, this.target, {this.external = false});

  final String type;

  /// Path inside the package ("word/media/image1.png") or an outside address.
  final String target;
  final bool external;
}

/// The unzipped .docx file.
class DocxPackage {
  DocxPackage._(this._files);

  final Map<String, ArchiveFile> _files;

  /// Opens [bytes]; throws a [FormatException] if the zip has no [requiredPart]
  /// (the main part of a Word / PowerPoint file).
  factory DocxPackage.open(Uint8List bytes, {String requiredPart = 'word/document.xml'}) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } on Object {
      throw const FormatException('Not a zip file');
    }
    final files = {for (final f in archive.files) if (f.isFile) f.name.replaceAll('\\', '/'): f};
    if (!files.containsKey(requiredPart)) throw FormatException('No $requiredPart');
    return DocxPackage._(files);
  }

  bool has(String path) => _files.containsKey(path);

  Uint8List? bytes(String path) {
    final f = _files[path];
    if (f == null) return null;
    return Uint8List.fromList(f.content as List<int>);
  }

  XmlDocument? xml(String path) {
    final b = bytes(path);
    if (b == null) return null;
    return XmlDocument.parse(utf8.decode(b, allowMalformed: true));
  }

  /// Relationships of [part] (e.g. "word/document.xml"), by id.
  Map<String, DocxRel> rels(String part) {
    final slash = part.lastIndexOf('/');
    final dir = slash < 0 ? '' : part.substring(0, slash + 1);
    final file = slash < 0 ? part : part.substring(slash + 1);
    final doc = xml('${dir}_rels/$file.rels');
    final out = <String, DocxRel>{};
    if (doc == null) return out;
    for (final r in doc.rootElement.childElements) {
      final id = r.getAttribute('Id');
      final target = r.getAttribute('Target');
      if (id == null || target == null) continue;
      final external = r.getAttribute('TargetMode') == 'External';
      out[id] = DocxRel(r.getAttribute('Type') ?? '', external ? target : _resolve(dir, target), external: external);
    }
    return out;
  }

  static String _resolve(String dir, String target) {
    if (target.startsWith('/')) return target.substring(1);
    final parts = <String>[...dir.split('/').where((s) => s.isNotEmpty)];
    for (final seg in target.split('/')) {
      if (seg == '..') {
        if (parts.isNotEmpty) parts.removeLast();
      } else if (seg != '.' && seg.isNotEmpty) {
        parts.add(seg);
      }
    }
    return parts.join('/');
  }
}
