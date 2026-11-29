/// Decode size for a photo shown as a small thumbnail.
///
/// A phone camera photo is around 4000 px wide. Shown in a 72 pt tile it is
/// still decoded at full size unless the image widget is told otherwise -
/// roughly 50 MB of pixels per photo, decoded on the UI isolate's raster
/// budget, for a tile a few hundred pixels across. Passing the value from
/// [tpThumbnailCacheWidth] as `cacheWidth` decodes it at the size the tile
/// actually needs, so a screen of thumbnails opens and scrolls without the
/// stall.
///
/// Only the width is bounded, so the decoder keeps the photo's own aspect
/// ratio. For `BoxFit.cover` the decoded image must cover the tile on BOTH
/// axes. A portrait photo is covered when its width covers the tile width; a
/// landscape photo decodes shorter than it is wide, so its HEIGHT is the side
/// that runs short. The width is therefore the larger of the tile width and
/// the tile height times [tpThumbnailMaxLandscapeAspect] (16:9, the widest
/// photo a phone camera takes), in physical pixels. A 4:3 or 16:9 landscape
/// photo in a square tile then still fills it without upscaling; only a
/// panorama wider than 16:9 would decode slightly short.
library;

import 'package:flutter/widgets.dart';

/// The widest landscape aspect ratio a decoded thumbnail is sized to cover.
const double tpThumbnailMaxLandscapeAspect = 16 / 9;

/// Physical-pixel decode width for a thumbnail of [width] x [height]
/// logical pixels ([height] defaults to [width], a square tile), or null
/// when the size is not known (unbounded layout), in which case the image is
/// decoded as before.
int? tpThumbnailCacheWidth(
  BuildContext context,
  double width, [
  double? height,
]) {
  final double h = height ?? width;
  final double coverWidth = width > h * tpThumbnailMaxLandscapeAspect
      ? width
      : h * tpThumbnailMaxLandscapeAspect;
  if (!coverWidth.isFinite || coverWidth <= 0) return null;
  final double ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  return (coverWidth * ratio).ceil();
}
