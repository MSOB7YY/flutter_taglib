// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:flutter_taglib/flutter_taglib.dart';

void main() {
  group('TagLib Basic Reading', () {
    test('Read MP3 metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).mp3');
      expect(file, isNotNull);
      if (file != null) {
        print('MP3 Title: "${file.title}"');
        print('MP3 Artist: "${file.artist}"');
        print('MP3 Album: "${file.album}"');
        print('MP3 Duration: ${file.duration}');
        print('MP3 Bitrate: ${file.bitrate} kbps');
        print('MP3 SampleRate: ${file.sampleRate} Hz');
        print('MP3 Channels: ${file.channels}');
        
        print('MP3 BitrateMode: ${file.bitrateMode}');
        print('MP3 AudioInfo: ${file.audioInfo}');
        
        expect(file.title, isNotEmpty);
        expect(file.artist, isNotEmpty);
        expect(file.duration.inSeconds, greaterThan(0));
        expect(file.bitrateMode, anyOf('CBR', 'VBR'));
        expect(file.audioInfo.duration, equals(file.duration));
        expect(file.audioInfo.bitrate, equals(file.bitrate));
        expect(file.audioInfo.bitrateMode, equals(file.bitrateMode));
        file.close();
      }
    });

    test('Read FLAC metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).flac');
      expect(file, isNotNull);
      if (file != null) {
        print('FLAC Title: "${file.title}"');
        print('FLAC Artist: "${file.artist}"');
        print('FLAC Duration: ${file.duration}');
        print('FLAC BitrateMode: ${file.bitrateMode}');
        print('FLAC AudioInfo: ${file.audioInfo}');
        expect(file.title, isNotEmpty);
        expect(file.artist, isNotEmpty);
        expect(file.bitrateMode, equals('VBR'));
        expect(file.audioInfo.bitrateMode, equals('VBR'));
        file.close();
      }
    });

    test('Read M4A metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).m4a');
      expect(file, isNotNull);
      if (file != null) {
        print('M4A Title: "${file.title}"');
        print('M4A Artist: "${file.artist}"');
        expect(file.title, isNotEmpty);
        file.close();
      }
    });

    test('Read OGG metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).ogg');
      expect(file, isNotNull);
      if (file != null) {
        print('OGG Title: "${file.title}"');
        expect(file.title, isNotEmpty);
        file.close();
      }
    });

    test('Read WAV metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).wav');
      expect(file, isNotNull);
      if (file != null) {
        print('WAV Title: "${file.title}"');
        print('WAV BitrateMode: ${file.bitrateMode}');
        print('WAV AudioInfo: ${file.audioInfo}');
        expect(file.title, isNotEmpty);
        expect(file.bitrateMode, equals('CBR'));
        expect(file.audioInfo.bitrateMode, equals('CBR'));
        file.close();
      }
    });

    test('Read APE metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).ape');
      expect(file, isNotNull);
      if (file != null) {
        print('APE Title: "${file.title}"');
        print('APE Artist: "${file.artist}"');
        print('APE Album: "${file.album}"');
        print('APE Duration: ${file.duration}');
        print('APE SampleRate: ${file.sampleRate} Hz');
        print('APE Channels: ${file.channels}');
        expect(file.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(file.artist, equals('Terry A. Davis'));
        expect(file.album, equals('TempleOS Hymns'));
        expect(file.genre, equals('Electronic'));
        expect(file.year, equals(2020));
        expect(file.track, equals(1));
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));
        expect(file.channels, equals(2));
        file.close();
      }
    });

    test('Read AIFF metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).aiff');
      expect(file, isNotNull);
      if (file != null) {
        print('AIFF Title: "${file.title}"');
        print('AIFF Artist: "${file.artist}"');
        print('AIFF Album: "${file.album}"');
        print('AIFF Duration: ${file.duration}');
        print('AIFF SampleRate: ${file.sampleRate} Hz');
        print('AIFF Channels: ${file.channels}');
        expect(file.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(file.artist, equals('Terry A. Davis'));
        expect(file.album, equals('TempleOS Hymns'));
        expect(file.genre, equals('Electronic'));
        expect(file.year, equals(2020));
        expect(file.track, equals(1));
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));
        expect(file.channels, equals(2));
        file.close();
      }
    });
  });

  group('TagLib Format Detection', () {
    final expectedFormats = <String, Object>{
      'mp3': 'MP3',
      'flac': 'FLAC',
      'ogg': 'VORBIS',
      'opus': 'OPUS',
      'wav': 'WAV',
      'aiff': 'AIFF',
      // The container reports its codec, which depends on how the asset was encoded.
      'm4a': anyOf('AAC', 'ALAC', 'MP4'),
    };

    for (final entry in expectedFormats.entries) {
      test('Detect ${entry.key.toUpperCase()} format', () {
        final path =
            'test/assets/01 TempleOS Hymn Risen (Remix).${entry.key}';
        if (!File(path).existsSync()) {
          markTestSkipped('Missing asset: $path');
          return;
        }

        final file = TagLibFile.open(path);
        expect(file, isNotNull);
        if (file != null) {
          print('${entry.key.toUpperCase()} Format: ${file.format}');
          expect(file.format, entry.value);
          expect(file.audioInfo.format, equals(file.format));
          file.close();
        }
      });
    }
  });

  group('TagLib Lossless Detection', () {
    final expectedLossless = <String, bool>{
      'mp3': false,
      'flac': true,
      'ogg': false,
      'opus': false,
      'wav': true,
      'aiff': true,
    };

    for (final entry in expectedLossless.entries) {
      test('Detect lossless for ${entry.key.toUpperCase()}', () {
        final path = 'test/assets/01 TempleOS Hymn Risen (Remix).${entry.key}';
        if (!File(path).existsSync()) {
          markTestSkipped('Missing asset: $path');
          return;
        }

        final file = TagLibFile.open(path);
        expect(file, isNotNull);
        if (file != null) {
          print('${entry.key.toUpperCase()} isLossless: ${file.isLossless}');
          expect(file.isLossless, equals(entry.value));
          expect(file.audioInfo.isLossless, equals(file.isLossless));
          file.close();
        }
      });
    }

    test('M4A resolves lossless from its codec', () {
      final file = TagLibFile.open(
        'test/assets/01 TempleOS Hymn Risen (Remix).m4a',
      );
      expect(file, isNotNull);
      if (file != null) {
        // The container holds either AAC (lossy) or ALAC (lossless), so the
        // verdict must agree with the codec reported by [format].
        print('M4A format: ${file.format}, isLossless: ${file.isLossless}');
        switch (file.format) {
          case 'ALAC':
            expect(file.isLossless, isTrue);
          case 'AAC':
            expect(file.isLossless, isFalse);
          default:
            expect(file.isLossless, isNull);
        }
        file.close();
      }
    });
  });

  group('TagLib Front Cover', () {
    test('frontCover matches the picture list result', () {
      final file = TagLibFile.open(
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
      );
      expect(file, isNotNull);
      if (file != null) {
        final frontCover = file.coverData;
        final pictures = file.pictures;

        if (pictures.isEmpty) {
          expect(frontCover, isNull);
        } else {
          expect(frontCover, isNotNull);
          print('Front cover: ${frontCover!.length} bytes');
          final expected = pictures[TagLibFile.coverIndexOf(pictures)];
          expect(frontCover, equals(expected.bytes));
        }
        file.close();
      }
    });

    test('frontCover is repeatable', () {
      final file = TagLibFile.open(
        'test/assets/01 TempleOS Hymn Risen (Remix).flac',
      );
      expect(file, isNotNull);
      if (file != null) {
        // The native side caches then releases the bytes per call, so a second
        // read must return the same data rather than null or a truncated buffer.
        expect(file.coverData, equals(file.coverData));
        file.close();
      }
    });
  });

  group('TagLib Metadata Modifying', () {
    late Directory tempDir;
    late File tempFile;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('taglib_test');
      final original = File('test/assets/01 TempleOS Hymn Risen (Remix).mp3');
      tempFile = File('${tempDir.path}/temp_test.mp3');
      original.copySync(tempFile.path);
    });

    tearDown(() {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (e) {
        print('Failed to delete temp dir: $e');
      }
    });

    test('Write and read back metadata fields', () {
      final file = TagLibFile.open(tempFile.path);
      expect(file, isNotNull);

      file!.title = 'Modified Title FFI';
      file.artist = 'Modified Artist FFI';
      file.album = 'Modified Album FFI';
      file.genre = 'Electronic';
      file.comment = 'Test Comment for FFI';
      file.year = 2026;
      file.track = 12;

      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Read back to verify
      final file2 = TagLibFile.open(tempFile.path);
      expect(file2, isNotNull);
      expect(file2!.title, equals('Modified Title FFI'));
      expect(file2.artist, equals('Modified Artist FFI'));
      expect(file2.album, equals('Modified Album FFI'));
      expect(file2.genre, equals('Electronic'));
      expect(file2.comment, equals('Test Comment for FFI'));
      expect(file2.year, equals(2026));
      expect(file2.track, equals(12));
      file2.close();
    });

    test('Write, read and remove cover art', () {
      final file = TagLibFile.open(tempFile.path);
      expect(file, isNotNull);

      final coverBytes = File('test/assets/cover.jpg').readAsBytesSync();
      
      // Write cover
      final success = file!.setCover(data: coverBytes, mimeType: 'image/jpeg');
      expect(success, isTrue);
      
      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Read back
      final file2 = TagLibFile.open(tempFile.path);
      expect(file2, isNotNull);
      expect(file2!.hasCover, isTrue);
      expect(file2.coverMimeType, equals('image/jpeg'));
      
      final readBytes = file2.coverData;
      expect(readBytes, isNotNull);
      expect(readBytes!.length, equals(coverBytes.length));
      expect(readBytes[0], equals(coverBytes[0])); // Verify header bytes match

      // Remove cover
      final removeSuccess = file2.setCover(data: null);
      expect(removeSuccess, isTrue);
      final saved2 = file2.save();
      expect(saved2, isTrue);
      file2.close();

      // Check that cover is gone
      final file3 = TagLibFile.open(tempFile.path);
      expect(file3, isNotNull);
      expect(file3!.hasCover, isFalse);
      expect(file3.coverData, isNull);
      file3.close();
    });

    test('Write and read back multiple embedded pictures', () {
      final tempMultiPic = File('${tempDir.path}/temp_multi_pic.mp3');
      File('test/assets/01 TempleOS Hymn Risen (Remix).mp3').copySync(
        tempMultiPic.path,
      );

      final file = TagLibFile.open(tempMultiPic.path);
      expect(file, isNotNull);
      if (file != null) {
        final coverBytes = File('test/assets/cover.jpg').readAsBytesSync();
        final saved = file.setPictures([
          Picture(
            bytes: coverBytes,
            mimeType: 'image/jpeg',
            pictureType: 'Front Cover',
            description: 'front',
          ),
          Picture(
            bytes: coverBytes,
            mimeType: 'image/jpeg',
            pictureType: 'Back Cover',
            description: 'back',
          ),
        ]);
        expect(saved, isTrue);
        expect(file.save(), isTrue);
        file.close();

        final file2 = TagLibFile.open(tempMultiPic.path);
        expect(file2, isNotNull);
        if (file2 != null) {
          expect(file2.pictures.length, equals(2));
          expect(file2.pictures.first.pictureType, equals('Front Cover'));
          expect(file2.pictures.first.description, equals('front'));
          expect(file2.pictures.last.pictureType, equals('Back Cover'));
          expect(file2.pictures.last.description, equals('back'));

          final backCover = file2.pictureOfType('Back Cover');
          expect(backCover, isNotNull);
          expect(backCover!.description, equals('back'));
          expect(backCover.bytes, equals(coverBytes));
          expect(file2.pictureOfType('Media'), isNull);
          file2.close();
        }
      }
    });

    test('Tags with several values keep their order over saves', () {
      const cases = [
        ['B', 'A'],
        ['D', 'A', 'C', 'B'],
      ];
      const extensions = ['mp3', 'flac', 'ogg', 'opus', 'wma'];
      for (final extension in extensions) {
        for (final values in cases) {
          final path = '${tempDir.path}/values_order_${values.length}.$extension';
          File('test/assets/01 TempleOS Hymn Risen (Remix).$extension').copySync(path);

          final file = TagLibFile.open(path)!;
          expect(file.setProperties({...file.properties, 'ARTISTS': values}), isEmpty, reason: extension);
          expect(file.save(), isTrue, reason: extension);
          file.close();

          for (int saves = 1; saves <= 3; saves++) {
            final reason = '$extension after $saves saves';
            final savedFile = TagLibFile.open(path)!;
            expect(savedFile.properties['ARTISTS'], values, reason: reason);
            expect(savedFile.save(), isTrue, reason: reason);
            savedFile.close();
          }
        }
      }
    });

    test('A back cover alone is never the cover', () {
      final coverBytes = File('test/assets/cover.jpg').readAsBytesSync();
      final otherBytes = Uint8List.fromList([...coverBytes, 0]);
      Picture picture(Uint8List bytes, String pictureType) => Picture(bytes: bytes, mimeType: 'image/jpeg', pictureType: pictureType);
      final cases = <(List<Picture>, Uint8List?)>[
        ([picture(coverBytes, 'Back Cover')], null),
        ([picture(coverBytes, 'Back Cover'), picture(otherBytes, 'Other')], otherBytes),
        ([picture(otherBytes, 'Back Cover'), picture(coverBytes, 'Front Cover')], coverBytes),
        ([picture(otherBytes, 'Other'), picture(coverBytes, 'Front Cover')], coverBytes),
      ];
      const extensions = ['mp3', 'flac', 'ogg', 'opus', 'wma'];
      for (final extension in extensions) {
        for (final (index, (pictures, expectedCover)) in cases.indexed) {
          final reason = '$extension case $index';
          final path = '${tempDir.path}/cover_pick_$index.$extension';
          File('test/assets/01 TempleOS Hymn Risen (Remix).$extension').copySync(path);

          final file = TagLibFile.open(path)!;
          expect(file.setPictures(pictures), isTrue, reason: reason);
          expect(file.save(), isTrue, reason: reason);
          file.close();

          final readFile = TagLibFile.open(path)!;
          final readPictures = readFile.pictures;
          expect(readPictures.map((e) => e.pictureType), pictures.map((e) => e.pictureType), reason: reason);
          expect(readFile.hasCover, expectedCover != null, reason: reason);
          expect(readFile.coverData, expectedCover, reason: reason);
          expect(readFile.coverMimeType, expectedCover == null ? null : 'image/jpeg', reason: reason);
          final coverIndex = TagLibFile.coverIndexOf(readPictures);
          final coverOfIndex = coverIndex == -1 ? null : readPictures[coverIndex].bytes;
          expect(coverOfIndex, expectedCover, reason: reason);
          readFile.close();
        }
      }
    });

    test('setCover replaces only the cover', () {
      final coverBytes = File('test/assets/cover.jpg').readAsBytesSync();
      final otherBytes = Uint8List.fromList([...coverBytes, 0]);
      final backBytes = Uint8List.fromList([...coverBytes, 1]);
      final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, ...List.filled(32, 0)]);
      Picture picture(Uint8List bytes, String pictureType) => Picture(bytes: bytes, mimeType: 'image/jpeg', pictureType: pictureType);
      final cases = <(List<Picture>, Uint8List?, List<(String, Uint8List)>, String?)>[
        ([picture(backBytes, 'Back Cover')], coverBytes, [('Front Cover', coverBytes), ('Back Cover', backBytes)], 'image/jpeg'),
        (
          [picture(otherBytes, 'Other'), picture(backBytes, 'Front Cover'), picture(backBytes, 'Back Cover')],
          coverBytes,
          [('Other', otherBytes), ('Front Cover', coverBytes), ('Back Cover', backBytes)],
          'image/jpeg',
        ),
        ([picture(otherBytes, 'Back Cover'), picture(otherBytes, 'Other')], pngBytes, [('Back Cover', otherBytes), ('Front Cover', pngBytes)], 'image/png'),
        ([picture(coverBytes, 'Front Cover'), picture(backBytes, 'Back Cover')], null, [('Back Cover', backBytes)], null),
        ([picture(backBytes, 'Back Cover')], null, [('Back Cover', backBytes)], null),
        ([], pngBytes, [('Front Cover', pngBytes)], 'image/png'),
      ];
      const extensions = ['mp3', 'flac', 'ogg', 'opus', 'wma'];
      for (final extension in extensions) {
        for (final (index, (pictures, newCover, expectedPictures, expectedMimeType)) in cases.indexed) {
          final reason = '$extension case $index';
          final path = '${tempDir.path}/set_cover_$index.$extension';
          File('test/assets/01 TempleOS Hymn Risen (Remix).$extension').copySync(path);

          final file = TagLibFile.open(path)!;
          expect(file.setPictures(pictures), isTrue, reason: reason);
          expect(file.setCover(data: newCover), isTrue, reason: reason);
          expect(file.save(), isTrue, reason: reason);
          file.close();

          final readFile = TagLibFile.open(path)!;
          final readPictures = readFile.pictures;
          expect(readPictures.map((e) => e.pictureType), expectedPictures.map((e) => e.$1), reason: reason);
          expect(readPictures.map((e) => e.bytes), expectedPictures.map((e) => e.$2), reason: reason);
          expect(readFile.coverData, newCover, reason: reason);
          expect(readFile.coverMimeType, expectedMimeType, reason: reason);
          readFile.close();
        }
      }
    });

    test('Write and read back metadata fields for APE', () {
      final tempApe = File('${tempDir.path}/temp_test.ape');
      File('test/assets/01 TempleOS Hymn Risen (Remix).ape').copySync(tempApe.path);

      final file = TagLibFile.open(tempApe.path);
      expect(file, isNotNull);
      if (file != null) {
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));

        file.title = 'APE Modified Title';
        file.artist = 'APE Modified Artist';
        file.album = 'APE Modified Album';

        final saved = file.save();
        expect(saved, isTrue);
        file.close();

        // Read back to verify
        final file2 = TagLibFile.open(tempApe.path);
        expect(file2, isNotNull);
        if (file2 != null) {
          expect(file2.title, equals('APE Modified Title'));
          expect(file2.artist, equals('APE Modified Artist'));
          expect(file2.album, equals('APE Modified Album'));
          file2.close();
        }
      }
    });

    test('Write and read back metadata fields for AIFF', () {
      final tempAiff = File('${tempDir.path}/temp_test.aiff');
      File('test/assets/01 TempleOS Hymn Risen (Remix).aiff').copySync(tempAiff.path);

      final file = TagLibFile.open(tempAiff.path);
      expect(file, isNotNull);
      if (file != null) {
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));

        file.title = 'AIFF Modified Title';
        file.artist = 'AIFF Modified Artist';
        file.album = 'AIFF Modified Album';

        final saved = file.save();
        expect(saved, isTrue);
        file.close();

        // Read back to verify
        final file2 = TagLibFile.open(tempAiff.path);
        expect(file2, isNotNull);
        if (file2 != null) {
          expect(file2.title, equals('AIFF Modified Title'));
          expect(file2.artist, equals('AIFF Modified Artist'));
          expect(file2.album, equals('AIFF Modified Album'));
          file2.close();
        }
      }
    });

    test('Read, write and read back properties (PropertyMap)', () {
      final file = TagLibFile.open(tempFile.path);
      expect(file, isNotNull);

      // Read current properties
      final initialProps = file!.properties;
      expect(initialProps, isNotEmpty);
      expect(initialProps.containsKey(TagProperties.title), isTrue);

      // Set new properties
      final unsupported = file.setProperties({
        TagProperties.albumArtist: ['Custom Album Artist'],
        TagProperties.composer: ['Custom Composer'],
      });
      // MP3 should support ALBUMARTIST and COMPOSER via ID3v2
      expect(unsupported, isEmpty);

      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Read back to verify
      final file2 = TagLibFile.open(tempFile.path);
      expect(file2, isNotNull);
      final newProps = file2!.properties;
      expect(newProps[TagProperties.albumArtist], equals(['Custom Album Artist']));
      expect(newProps[TagProperties.composer], equals(['Custom Composer']));
      file2.close();
    });

    test('Batch read with auto isolate count (readBatchAsync)', () async {
      final paths = [
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
        'test/assets/01 TempleOS Hymn Risen (Remix).flac',
        'test/assets/01 TempleOS Hymn Risen (Remix).wav',
      ];
      final results = await TagLibFile.readBatchAsync(
        paths,
        isolateCount: 0, // Auto CPU cores
      );
      expect(results.length, equals(3));
      expect(results[0].title, equals('TempleOS Hymn Risen (Remix)'));
      expect(results[1].title, equals('TempleOS Hymn Risen (Remix)'));
      expect(results[2].title, equals('TempleOS Hymn Risen (Remix)'));
    });

    test('Batch read with readCover enabled (readBatchAsync)', () async {
      final paths = [
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
        'test/assets/01 TempleOS Hymn Risen (Remix).flac',
      ];
      final results = await TagLibFile.readBatchAsync(
        paths,
        readCover: true,
      );
      expect(results.length, equals(2));
      for (final res in results) {
        expect(res.success, isTrue);
        if (res.hasCover) {
          expect(res.coverData, isNotNull);
          expect(res.coverData!.isNotEmpty, isTrue);
        }
      }
    });

    test('Native batch read matches single file reads (readBatchNative)', () async {
      final assets = Directory('test/assets').listSync().whereType<File>().map((f) => f.path).toList();
      const missingPath = 'test/assets/does not exist.mp3';
      final paths = [
        for (var i = 0; i < 20; i++) ...assets,
        missingPath,
      ];

      final results = await TagLibFile.readBatchNative(paths, threads: 6, readCover: true).toList();
      expect(results.length, equals(paths.length));
      expect(results.map((r) => r.index).toSet().length, equals(paths.length));

      for (final res in results) {
        expect(res.path, equals(paths[res.index]));
        final file = TagLibFile.open(res.path);
        if (file == null) {
          expect(res.success, isFalse);
          expect(res.properties, isEmpty);
          continue;
        }
        expect(res.success, isTrue);
        expect(res.properties, equals(_propertiesWithTagFallbacks(file)));
        final info = res.audioInfo!;
        final expectedInfo = file.audioInfo;
        expect(info.format, equals(expectedInfo.format));
        expect(info.isLossless, equals(expectedInfo.isLossless));
        expect(info.duration, equals(expectedInfo.duration));
        expect(info.bitrate, equals(expectedInfo.bitrate));
        expect(info.bitrateMode, equals(expectedInfo.bitrateMode));
        expect(info.sampleRate, equals(expectedInfo.sampleRate));
        expect(info.channels, equals(expectedInfo.channels));
        expect(info.bitsPerSample, equals(expectedInfo.bitsPerSample));
        expect(res.coverData, equals(file.coverData));
        file.close();
      }
      expect(results.where((r) => r.path == missingPath).single.success, isFalse);
    });

    test('Native batch read without covers (readBatchNative)', () async {
      final results = await TagLibFile.readBatchNative([
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
      ]).toList();
      expect(results.single.success, isTrue);
      expect(results.single.coverData, isNull);
      expect(results.single.properties[TagProperties.title], equals(['TempleOS Hymn Risen (Remix)']));
    });

    test('Native batch read takes the matroska segment title (readBatchNative)', () async {
      const path = 'test/assets/01 TempleOS Hymn Risen (Remix).webm';
      final file = TagLibFile.open(path)!;
      expect(file.properties.containsKey(TagProperties.title), isFalse);
      file.close();

      final results = await TagLibFile.readBatchNative([path]).toList();
      expect(results.single.properties[TagProperties.title], equals(['TempleOS Hymn Risen (Remix)']));
    });

    test('Native batch read takes DESCRIPTION as the xiph comment (readBatchNative)', () async {
      final xiphFile = File('${tempDir.path}/temp_test.opus');
      File('test/assets/01 TempleOS Hymn Risen (Remix).opus').copySync(xiphFile.path);

      void setTags(Map<String, List<String>> tags) {
        final file = TagLibFile.open(xiphFile.path)!;
        file.setProperties({...file.properties, ...tags});
        expect(file.save(), isTrue);
        file.close();
      }

      setTags({'DESCRIPTION': ['the description']});
      final described = await TagLibFile.readBatchNative([xiphFile.path]).toList();
      expect(described.single.properties[TagProperties.comment], equals(['the description']));
      expect(described.single.properties['DESCRIPTION'], equals(['the description']));

      setTags({TagProperties.comment: ['the comment']});
      final commented = await TagLibFile.readBatchNative([xiphFile.path]).toList();
      expect(commented.single.properties[TagProperties.comment], equals(['the comment']));
    });
  });

  group('Chapters', () {
    const chapters = [
      TagLibChapter(start: Duration.zero, title: 'Intro – ابدأ'),
      TagLibChapter(start: Duration(milliseconds: 1250), title: 'Second'),
      TagLibChapter(start: Duration(milliseconds: 2500), title: 'Outro'),
    ];

    for (final ext in ['mp3', 'm4a', 'flac', 'ogg', 'opus', 'wav', 'aiff']) {
      test('Write, read & remove chapters ($ext)', () async {
        final dir = Directory.systemTemp.createTempSync('flutter_taglib_chapters');
        try {
          final path = '${dir.path}/chapters.$ext';
          File('test/assets/01 TempleOS Hymn Risen (Remix).$ext').copySync(path);
          final file = TagLibFile.open(path)!;
          expect(file.setChapters(chapters), isTrue);
          expect(file.save(), isTrue);
          file.close();

          final res = (await TagLibFile.readBatchNative([path], readChapters: true).toList()).single;
          expect(res.chapters.map((c) => c.start), equals(chapters.map((c) => c.start)));
          expect(res.chapters.map((c) => c.title), equals(chapters.map((c) => c.title)));

          final reopened = TagLibFile.open(path)!;
          expect(reopened.setChapters(const []), isTrue);
          expect(reopened.save(), isTrue);
          reopened.close();
          final cleared = (await TagLibFile.readBatchNative([path], readChapters: true).toList()).single;
          expect(cleared.chapters, isEmpty);
        } finally {
          dir.deleteSync(recursive: true);
        }
      });
    }

    test('Chapters are only read when requested', () async {
      final dir = Directory.systemTemp.createTempSync('flutter_taglib_chapters');
      try {
        final path = '${dir.path}/chapters.mp3';
        File('test/assets/01 TempleOS Hymn Risen (Remix).mp3').copySync(path);
        final file = TagLibFile.open(path)!;
        file.setChapters(chapters);
        file.save();
        file.close();
        final res = (await TagLibFile.readBatchNative([path]).toList()).single;
        expect(res.chapters, isEmpty);
      } finally {
        dir.deleteSync(recursive: true);
      }
    });
  });

  group('Popularimeters', () {
    const popularimeters = [
      TagLibPopularimeter(email: 'Windows Media Player 9 Series', rating: 196),
      TagLibPopularimeter(email: 'no@email', rating: 64, counter: 12),
      TagLibPopularimeter(email: '', rating: 255, counter: 4294967295),
    ];

    Future<List<TagLibPopularimeter>> readBatch(String path) async {
      final res = (await TagLibFile.readBatchNative([path]).toList()).single;
      return res.popularimeters;
    }

    String copyAsset(Directory dir, String ext) {
      final path = '${dir.path}/popm.$ext';
      File('test/assets/01 TempleOS Hymn Risen (Remix).$ext').copySync(path);
      return path;
    }

    for (final ext in ['mp3', 'wav', 'aiff']) {
      test('Write, read & remove popularimeters ($ext)', () async {
        final dir = Directory.systemTemp.createTempSync('flutter_taglib_popm');
        try {
          final path = copyAsset(dir, ext);
          final file = TagLibFile.open(path)!;
          expect(file.readPopularimeters(), isEmpty);
          expect(file.setPopularimeters(popularimeters), isTrue);
          expect(file.save(), isTrue);
          file.close();

          final reopened = TagLibFile.open(path)!;
          expect(reopened.readPopularimeters(), equals(popularimeters));
          expect(reopened.title, equals('TempleOS Hymn Risen (Remix)'));
          expect(await readBatch(path), equals(popularimeters));

          expect(reopened.setPopularimeters(const []), isTrue);
          expect(reopened.save(), isTrue);
          reopened.close();
          final cleared = TagLibFile.open(path)!;
          expect(cleared.readPopularimeters(), isEmpty);
          cleared.close();
          expect(await readBatch(path), isEmpty);
        } finally {
          dir.deleteSync(recursive: true);
        }
      });

      test('setProperties keeps popularimeters ($ext)', () async {
        final dir = Directory.systemTemp.createTempSync('flutter_taglib_popm');
        try {
          final path = copyAsset(dir, ext);
          final file = TagLibFile.open(path)!;
          file.setPopularimeters(popularimeters);
          file.save();
          file.close();

          final reopened = TagLibFile.open(path)!;
          final properties = reopened.properties;
          properties['TITLE'] = ['New Title'];
          properties['RATING'] = ['80'];
          reopened.setProperties(properties);
          expect(reopened.save(), isTrue);
          reopened.close();

          final res = (await TagLibFile.readBatchNative([path]).toList()).single;
          expect(res.properties['TITLE'], equals(['New Title']));
          expect(res.properties['RATING'], equals(['80']));
          expect(res.popularimeters, equals(popularimeters));
        } finally {
          dir.deleteSync(recursive: true);
        }
      });
    }

    test('Untagged mp3 gets a new ID3v2 tag holding only popularimeters', () async {
      final dir = Directory.systemTemp.createTempSync('flutter_taglib_popm');
      try {
        final path = copyAsset(dir, 'mp3');
        final file = TagLibFile.open(path)!;
        file.setProperties(const {});
        file.setPictures(const []);
        expect(file.save(), isTrue);
        file.close();

        final sizeBefore = File(path).lengthSync();
        final untagged = TagLibFile.open(path)!;
        expect(untagged.properties, isEmpty);
        expect(untagged.readPopularimeters(), isEmpty);
        expect(untagged.save(), isTrue);
        untagged.close();
        expect(File(path).lengthSync(), equals(sizeBefore)); // -- reading must not leave an empty tag behind

        final rated = TagLibFile.open(path)!;
        expect(rated.setPopularimeters(const [TagLibPopularimeter(email: 'a', rating: 1)]), isTrue);
        expect(rated.save(), isTrue);
        rated.close();
        expect(File(path).lengthSync(), greaterThan(sizeBefore));
        expect(await readBatch(path), equals(const [TagLibPopularimeter(email: 'a', rating: 1)]));
      } finally {
        dir.deleteSync(recursive: true);
      }
    });

    test('Rating is clamped to 0-255', () {
      final dir = Directory.systemTemp.createTempSync('flutter_taglib_popm');
      try {
        final path = copyAsset(dir, 'mp3');
        final file = TagLibFile.open(path)!;
        file.setPopularimeters(const [
          TagLibPopularimeter(email: 'high', rating: 300),
          TagLibPopularimeter(email: 'low', rating: -5),
        ]);
        file.save();
        file.close();
        final reopened = TagLibFile.open(path)!;
        expect(reopened.readPopularimeters()!.map((p) => p.rating), equals([255, 0]));
        reopened.close();
      } finally {
        dir.deleteSync(recursive: true);
      }
    });

    for (final ext in ['flac', 'm4a', 'ogg', 'opus', 'spx', 'ape', 'wv', 'mpc', 'webm']) {
      test('Formats without ID3v2 have no popularimeters ($ext)', () async {
        final dir = Directory.systemTemp.createTempSync('flutter_taglib_popm');
        try {
          final path = copyAsset(dir, ext);
          final file = TagLibFile.open(path)!;
          expect(file.readPopularimeters(), isNull);
          expect(file.setPopularimeters(popularimeters), isFalse);
          file.close();
          expect(await readBatch(path), isEmpty);
        } finally {
          dir.deleteSync(recursive: true);
        }
      });
    }
  });

  group('Tag types', () {
    const tagTypes = {
      'mp3': TagLibTagType.id3v2, 'wav': TagLibTagType.id3v2, 'aiff': TagLibTagType.id3v2, //
      'flac': TagLibTagType.xiphComment, 'ogg': TagLibTagType.xiphComment, 'opus': TagLibTagType.xiphComment, 'spx': TagLibTagType.xiphComment, //
      'm4a': TagLibTagType.mp4, 'ape': TagLibTagType.ape, 'wv': TagLibTagType.ape, 'mpc': TagLibTagType.ape, //
      'wma': TagLibTagType.asf, 'webm': TagLibTagType.matroska, //
    };
    for (final e in tagTypes.entries) {
      test('${e.key} keeps its tags in ${e.value.name}', () {
        final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).${e.key}')!;
        expect(file.getTagType(), e.value);
        file.close();
      });
    }
  });

  group('ASF rating', () {
    Future<int?> readBatch(String path) async {
      final res = (await TagLibFile.readBatchNative([path]).toList()).single;
      return res.asfSharedUserRating;
    }

    test('Write, read & remove WM/SharedUserRating', () async {
      final dir = Directory.systemTemp.createTempSync('flutter_taglib_asf');
      try {
        final path = '${dir.path}/rating.wma';
        File('test/assets/01 TempleOS Hymn Risen (Remix).wma').copySync(path);
        final file = TagLibFile.open(path)!;
        expect(file.readAsfSharedUserRating(), 0);
        expect(file.setAsfSharedUserRating(75), isTrue);
        expect(file.save(), isTrue);
        file.close();

        final reopened = TagLibFile.open(path)!;
        expect(reopened.readAsfSharedUserRating(), 75);
        expect(reopened.title, 'TempleOS Hymn Risen (Remix)');
        expect(await readBatch(path), 75);

        final properties = reopened.properties;
        properties['TITLE'] = ['New Title'];
        reopened.setProperties(properties);
        expect(reopened.save(), isTrue);
        reopened.close();
        expect(await readBatch(path), 75);

        final cleared = TagLibFile.open(path)!;
        expect(cleared.setAsfSharedUserRating(0), isTrue);
        expect(cleared.save(), isTrue);
        cleared.close();
        expect(await readBatch(path), 0);
      } finally {
        dir.deleteSync(recursive: true);
      }
    });

    test('Rating is clamped to 0-99', () {
      final dir = Directory.systemTemp.createTempSync('flutter_taglib_asf');
      try {
        final path = '${dir.path}/rating.wma';
        File('test/assets/01 TempleOS Hymn Risen (Remix).wma').copySync(path);
        final file = TagLibFile.open(path)!;
        file.setAsfSharedUserRating(300);
        file.save();
        file.close();
        final reopened = TagLibFile.open(path)!;
        expect(reopened.readAsfSharedUserRating(), 99);
        reopened.close();
      } finally {
        dir.deleteSync(recursive: true);
      }
    });

    test('A rating written as text is read, and replaced by a number', () async {
      final dir = Directory.systemTemp.createTempSync('flutter_taglib_asf');
      try {
        final path = '${dir.path}/rating.wma';
        File('test/assets/asf_text_rating.wma').copySync(path);
        expect(await readBatch(path), 75);
        final file = TagLibFile.open(path)!;
        expect(file.readAsfSharedUserRating(), 75);
        expect(file.setAsfSharedUserRating(50), isTrue);
        expect(file.save(), isTrue);
        file.close();
        expect(await readBatch(path), 50);
      } finally {
        dir.deleteSync(recursive: true);
      }
    });

    for (final ext in ['mp3', 'flac', 'm4a', 'webm']) {
      test('Formats other than ASF have no WM/SharedUserRating ($ext)', () async {
        final path = 'test/assets/01 TempleOS Hymn Risen (Remix).$ext';
        final file = TagLibFile.open(path)!;
        expect(file.readAsfSharedUserRating(), isNull);
        expect(file.setAsfSharedUserRating(50), isFalse);
        file.close();
        expect(await readBatch(path), isNull);
      });
    }
  });

  group('Explicit advisory', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('flutter_taglib_advisory'));
    tearDown(() => dir.deleteSync(recursive: true));

    String copyOf(String extension) {
      final path = '${dir.path}/advisory.$extension';
      File('test/assets/01 TempleOS Hymn Risen (Remix).$extension').copySync(path);
      return path;
    }

    Map<String, List<String>> writeAdvisory(String path, String key, String? value) {
      final file = TagLibFile.open(path)!;
      final properties = file.properties;
      if (value == null) {
        properties.remove(key);
      } else {
        properties[key] = [value];
      }
      final unsupported = file.setProperties(properties);
      expect(file.save(), isTrue);
      file.close();
      return unsupported;
    }

    Future<List<String>?> readBatch(String path) async {
      final res = (await TagLibFile.readBatchNative([path]).toList()).single;
      return res.properties[TagProperties.itunesAdvisory];
    }

    int indexOfAscii(List<int> bytes, String text) {
      final codes = text.codeUnits;
      for (int i = 0; i <= bytes.length - codes.length; i++) {
        int j = 0;
        while (j < codes.length && bytes[i + j] == codes[j]) {
          j++;
        }
        if (j == codes.length) return i;
      }
      return -1;
    }

    for (final extension in ['m4a', 'mp3', 'flac', 'ogg', 'opus', 'spx', 'wv', 'ape', 'mpc', 'aiff', 'wav', 'webm']) {
      test('Write, read & remove ($extension)', () async {
        final path = copyOf(extension);
        expect(writeAdvisory(path, TagProperties.itunesAdvisory, '1'), isEmpty);
        expect(await readBatch(path), ['1']);
        writeAdvisory(path, TagProperties.itunesAdvisory, '2');
        expect(await readBatch(path), ['2']);
        writeAdvisory(path, TagProperties.itunesAdvisory, null);
        expect(await readBatch(path), isNull);
      });
    }

    test('wma has no field for it', () {
      final path = copyOf('wma');
      final unsupported = writeAdvisory(path, TagProperties.itunesAdvisory, '1');
      expect(unsupported.keys, contains(TagProperties.itunesAdvisory));
    });

    test('mp4 keeps it in the rtng atom', () {
      final path = copyOf('m4a');
      writeAdvisory(path, TagProperties.itunesAdvisory, '1');
      final bytes = File(path).readAsBytesSync();
      expect(indexOfAscii(bytes, 'rtng'), isNot(-1));
      expect(indexOfAscii(bytes, TagProperties.itunesAdvisory), -1);
    });

    test('mp4 removal also drops an old freeform atom', () async {
      final path = copyOf('m4a');
      // -- the freeform name can't be written anymore, so a same-length name is patched in
      writeAdvisory(path, 'ITUNESADVISORZ', '1');
      final bytes = File(path).readAsBytesSync();
      final nameIndex = indexOfAscii(bytes, 'ITUNESADVISORZ');
      bytes[nameIndex + 13] = 'Y'.codeUnitAt(0);
      File(path).writeAsBytesSync(bytes);
      expect(await readBatch(path), ['1']);

      writeAdvisory(path, TagProperties.itunesAdvisory, '2');
      expect(await readBatch(path), ['2']);
      writeAdvisory(path, TagProperties.itunesAdvisory, null);
      expect(await readBatch(path), isNull);
      expect(indexOfAscii(File(path).readAsBytesSync(), TagProperties.itunesAdvisory), -1);
    });
  });

  group('HTTP Range Streaming', () {
    late HttpServer server;
    int totalBytesServed = 0;
    int rangeRequestCount = 0;

    setUp(() async {
      totalBytesServed = 0;
      rangeRequestCount = 0;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((HttpRequest request) async {
        final filePath = 'test/assets/01 TempleOS Hymn Risen (Remix).flac';
        final file = File(filePath);
        if (!file.existsSync()) {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          return;
        }

        final fileLength = await file.length();
        final rangeHeader = request.headers.value('Range');

        if (rangeHeader != null && rangeHeader.startsWith('bytes=')) {
          rangeRequestCount++;
          final parts = rangeHeader.substring(6).split('-');
          final start = int.parse(parts[0]);
          final end = parts.length > 1 && parts[1].isNotEmpty
              ? int.parse(parts[1])
              : fileLength - 1;
          final clampedEnd = end.clamp(start, fileLength - 1);
          final length = clampedEnd - start + 1;

          final raf = await file.open();
          await raf.setPosition(start);
          final bytes = await raf.read(length);
          await raf.close();

          totalBytesServed += bytes.length;

          request.response.statusCode = HttpStatus.partialContent;
          request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
          request.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-$clampedEnd/$fileLength',
          );
          request.response.headers.contentLength = bytes.length;
          request.response.add(bytes);
          await request.response.close();
        } else {
          request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
          request.response.headers.contentLength = fileLength;
          final bytes = await file.readAsBytes();
          totalBytesServed += bytes.length;
          request.response.add(bytes);
          await request.response.close();
        }
      });
    });

    tearDown(() async {
      await server.close(force: true);
    });

    test('Read metadata via HTTP Range requests without downloading full song', () async {
      final url = 'http://127.0.0.1:${server.port}/song.flac';
      final file = await TagLibFile.openUrlAsync(
        url,
        headers: {'Authorization': 'Bearer test-token'},
      );
      expect(file, isNotNull);
      if (file != null) {
        expect(file.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(file.artist, equals('Terry A. Davis'));
        expect(file.duration.inSeconds, greaterThan(0));
        expect(file.format, equals('FLAC'));
        expect(file.isLossless, isTrue);
        file.close();
      }

      print('HTTP Range Requests count: $rangeRequestCount, Total bytes served: $totalBytesServed');
      expect(rangeRequestCount, greaterThan(0));
      expect(totalBytesServed, lessThan(300 * 1024));
    });

    test('readMetadataAsync reads metadata and cover off-isolate via HTTP Range requests', () async {
      final url = 'http://127.0.0.1:${server.port}/song.flac';
      final meta = await TagLibFile.readMetadataAsync(
        url,
        headers: {'Authorization': 'Bearer test-token'},
        readCover: true,
      );
      expect(meta, isNotNull);
      if (meta != null) {
        expect(meta.success, isTrue);
        expect(meta.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(meta.artist, equals('Terry A. Davis'));
        expect(meta.duration.inSeconds, greaterThan(0));
      }
    });

    test('Native batch read via HTTP matches local reads, one connection per file (readBatchNative)', () async {
      final assets = Directory('test/assets').listSync().whereType<File>().where((f) => !f.path.endsWith('.jpg')).toList();
      var requestCount = 0;
      final connections = <int>{};
      final assetsServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      assetsServer.listen((request) async {
        requestCount++;
        connections.add(request.connectionInfo!.remotePort);
        expect(request.headers.value('Authorization'), equals('Bearer test-token'));
        final file = File('test/assets/${Uri.decodeComponent(request.uri.pathSegments.last)}');
        final fileLength = await file.length();
        final range = request.headers.value('Range')!.substring(6).split('-');
        final start = int.parse(range[0]);
        final end = int.parse(range[1]).clamp(start, fileLength - 1);
        final raf = await file.open();
        await raf.setPosition(start);
        final bytes = await raf.read(end - start + 1);
        await raf.close();
        request.response.statusCode = HttpStatus.partialContent;
        request.response.headers.set(HttpHeaders.contentRangeHeader, 'bytes $start-$end/$fileLength');
        request.response.headers.contentLength = bytes.length;
        request.response.add(bytes);
        await request.response.close();
      });

      final urls = [
        for (final f in assets) 'http://127.0.0.1:${assetsServer.port}/${Uri.encodeComponent(f.uri.pathSegments.last)}',
      ];
      final remote = await TagLibFile.readBatchNative(urls, readCover: true, headers: {'Authorization': 'Bearer test-token'}).toList();
      final local = await TagLibFile.readBatchNative(assets.map((f) => f.path).toList(), readCover: true).toList();
      await assetsServer.close(force: true);

      final localByIndex = {for (final r in local) r.index: r};
      for (final r in remote) {
        final l = localByIndex[r.index]!;
        expect(r.success, equals(l.success), reason: r.path);
        expect(r.properties, equals(l.properties), reason: r.path);
        expect(r.audioInfo?.duration, equals(l.audioInfo?.duration), reason: r.path);
        expect(r.audioInfo?.format, equals(l.audioInfo?.format), reason: r.path);
        expect(r.coverData, equals(l.coverData), reason: r.path);
      }
      print('HTTP batch: ${urls.length} files, $requestCount requests, ${connections.length} connections');
      if (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS) {
        expect(connections.length, lessThanOrEqualTo(urls.length));
      }
    });

    test('readMetadataAsync reads local file metadata and cover', () async {
      final meta = await TagLibFile.readMetadataAsync(
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
        readCover: true,
      );
      expect(meta, isNotNull);
      if (meta != null) {
        expect(meta.success, isTrue);
        expect(meta.title, isNotEmpty);
        expect(meta.artist, isNotEmpty);
        expect(meta.duration.inSeconds, greaterThan(0));
      }
    });
  });
}

/// what `readBatchNative` adds on top of `properties`, from `Tag::title()` and `Tag::comment()`.
Map<String, List<String>> _propertiesWithTagFallbacks(TagLibFile file) {
  final properties = file.properties;
  final title = file.title;
  if (!properties.containsKey(TagProperties.title) && title.isNotEmpty) properties[TagProperties.title] = [title];
  final hasComment = properties.keys.any((key) => key.startsWith(TagProperties.comment));
  final comment = file.comment;
  if (!hasComment && comment.isNotEmpty) properties[TagProperties.comment] = [comment];
  return properties;
}
