import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../domain/entities/folder.dart';

/// All folders with their document counts (live).
final foldersProvider = StreamProvider<List<Folder>>((ref) => ref.watch(folderRepositoryProvider).watchFolders());
