import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/avatar.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

class _TestLoadedImageProvider extends ImageProvider<_TestLoadedImageProvider> {
  const _TestLoadedImageProvider(this.id);

  final int id;

  @override
  Future<_TestLoadedImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_TestLoadedImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _TestLoadedImageProvider key,
    ImageDecoderCallback decode,
  ) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 4, 4),
      Paint()..color = const Color(0xFF2563EB),
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(4, 4);
    picture.dispose();
    return OneFrameImageStreamCompleter(
      SynchronousFuture<ImageInfo>(ImageInfo(image: image)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _TestLoadedImageProvider && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class _TestFailingImageProvider
    extends ImageProvider<_TestFailingImageProvider> {
  const _TestFailingImageProvider();

  @override
  Future<_TestFailingImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return Future<_TestFailingImageProvider>.error(
      Exception('Simulated image load failure'),
    );
  }

  @override
  ImageStreamCompleter loadImage(
    _TestFailingImageProvider key,
    ImageDecoderCallback decode,
  ) {
    throw UnimplementedError();
  }
}

void main() {
  group('ShadAvatar', () {
    testWidgets('renders sm, defaultSize, lg, and customSize accurately', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Row(
          children: [
            ShadAvatar(
              key: ValueKey('sm'),
              size: ShadAvatarSize.sm,
              fallback: ShadAvatarFallback(child: Text('SM')),
            ),
            ShadAvatar(
              key: ValueKey('default'),
              size: ShadAvatarSize.defaultSize,
              fallback: ShadAvatarFallback(child: Text('MD')),
            ),
            ShadAvatar(
              key: ValueKey('lg'),
              size: ShadAvatarSize.lg,
              fallback: ShadAvatarFallback(child: Text('LG')),
            ),
            ShadAvatar(
              key: ValueKey('custom'),
              customSize: 56.0,
              fallback: ShadAvatarFallback(child: Text('CU')),
            ),
          ],
        ),
      );

      expect(
        tester.getSize(find.byKey(const ValueKey('sm'))),
        const Size(24, 24),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('default'))),
        const Size(32, 32),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('lg'))),
        const Size(40, 40),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('custom'))),
        const Size(56, 56),
      );
    });

    testWidgets(
      'displays RawImage and hides ShadAvatarFallback when image loads',
      (tester) async {
        final statuses = <ShadAvatarImageStatus>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadAvatar(
              children: [
                ShadAvatarImage(
                  image: const _TestLoadedImageProvider(1),
                  alt: '@shadcn',
                  grayscale: true,
                  onStatusChange: statuses.add,
                ),
                const ShadAvatarFallback(child: Text('CN')),
              ],
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(RawImage), findsOneWidget);
        expect(find.text('CN'), findsNothing);
        expect(statuses, contains(ShadAvatarImageStatus.loaded));
      },
    );

    testWidgets(
      'gracefully falls back to ShadAvatarFallback on image error or null src',
      (tester) async {
        final statuses = <ShadAvatarImageStatus>[];

        await pumpShadApp(
          tester,
          Row(
            children: [
              ShadAvatar(
                image: ShadAvatarImage(
                  image: const _TestFailingImageProvider(),
                  onStatusChange: statuses.add,
                ),
                fallback: const ShadAvatarFallback(child: Text('ER')),
              ),
              const ShadAvatar(
                children: [
                  ShadAvatarImage(src: ''),
                  ShadAvatarFallback(child: Text('NU')),
                ],
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('ER'), findsOneWidget);
        expect(find.text('NU'), findsOneWidget);
        expect(find.byType(RawImage), findsNothing);
        expect(statuses, contains(ShadAvatarImageStatus.error));
      },
    );

    testWidgets('ShadAvatarFallback honors delay before rendering', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadAvatar(
            fallback: ShadAvatarFallback(
              delay: Duration(milliseconds: 200),
              child: Text('DL'),
            ),
          ),
        ),
      );

      expect(find.text('DL'), findsNothing);

      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('DL'), findsOneWidget);
    });

    testWidgets(
      'positions ShadAvatarBadge at bottom-right in LTR and bottom-left in RTL',
      (tester) async {
        Future<void> pumpWithBadge(TextDirection dir) async {
          await pumpShadApp(
            tester,
            const Center(
              child: ShadAvatar(
                size: ShadAvatarSize.lg,
                semanticLabel: 'User avatar',
                fallback: ShadAvatarFallback(child: Text('PP')),
                badge: ShadAvatarBadge(
                  backgroundColor: Color(0xFF16A34A),
                  semanticLabel: 'Online',
                  child: ShadIcon(ShadIconData.plus),
                ),
              ),
            ),
            textDirection: dir,
          );
        }

        await pumpWithBadge(TextDirection.ltr);
        final avatarLtr = tester.getCenter(find.byType(ShadAvatar));
        final badgeLtr = tester.getCenter(find.byType(ShadAvatarBadge));
        expect(badgeLtr.dx, greaterThan(avatarLtr.dx));
        expect(badgeLtr.dy, greaterThan(avatarLtr.dy));

        await pumpWithBadge(TextDirection.rtl);
        final avatarRtl = tester.getCenter(find.byType(ShadAvatar));
        final badgeRtl = tester.getCenter(find.byType(ShadAvatarBadge));
        expect(badgeRtl.dx, lessThan(avatarRtl.dx));
        expect(badgeRtl.dy, greaterThan(avatarRtl.dy));
      },
    );

    testWidgets(
      'ShadAvatarGroup overlaps avatars with ShadAvatarGroupCount in LTR, RTL, and dark theme',
      (tester) async {
        Widget buildGroup() {
          return const Center(
            child: ShadAvatarGroup(
              size: ShadAvatarSize.defaultSize,
              grayscale: true,
              children: [
                ShadAvatar(
                  key: ValueKey('a1'),
                  fallback: ShadAvatarFallback(child: Text('CN')),
                ),
                ShadAvatar(
                  key: ValueKey('a2'),
                  fallback: ShadAvatarFallback(child: Text('LR')),
                ),
                ShadAvatar(
                  key: ValueKey('a3'),
                  fallback: ShadAvatarFallback(child: Text('ER')),
                ),
                ShadAvatarGroupCount(
                  key: ValueKey('count'),
                  semanticLabel: '3 more users',
                  child: Text('+3'),
                ),
              ],
            ),
          );
        }

        await pumpShadApp(
          tester,
          buildGroup(),
          theme: const ShadThemeData.dark(),
          textDirection: TextDirection.ltr,
        );

        expect(find.text('CN'), findsOneWidget);
        expect(find.text('LR'), findsOneWidget);
        expect(find.text('ER'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);

        final groupSize = tester.getSize(find.byType(ShadAvatarGroup));
        // 4 items * 32px with 8px overlap on 3 junctions = 24*3 + 32 = 104px
        expect(groupSize.width, closeTo(104.0, 0.5));

        final a1Ltr = tester.getCenter(find.byKey(const ValueKey('a1')));
        final countLtr = tester.getCenter(find.byKey(const ValueKey('count')));
        expect(a1Ltr.dx, lessThan(countLtr.dx));

        await pumpShadApp(
          tester,
          buildGroup(),
          theme: const ShadThemeData.dark(),
          textDirection: TextDirection.rtl,
        );

        final a1Rtl = tester.getCenter(find.byKey(const ValueKey('a1')));
        final countRtl = tester.getCenter(find.byKey(const ValueKey('count')));
        expect(a1Rtl.dx, greaterThan(countRtl.dx));
      },
    );

    testWidgets('ShadAvatarGroupCount renders icon child', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadAvatarGroup(
            size: ShadAvatarSize.sm,
            children: [
              ShadAvatar(fallback: ShadAvatarFallback(child: Text('A'))),
              ShadAvatarGroupCount(child: ShadIcon(ShadIconData.plus)),
            ],
          ),
        ),
      );

      expect(find.byType(ShadIcon), findsOneWidget);
      expect(
        tester.getSize(find.byType(ShadAvatarGroupCount)),
        const Size(24, 24),
      );
    });
  });
}
