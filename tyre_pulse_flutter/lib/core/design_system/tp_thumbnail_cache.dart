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
/// The width is the LONGER side of the tile in physical pixels. With
/// `BoxFit.cover` the decoded width then always covers the tile for a
/// portrait or square photo, and a landscape photo in a square tile, so no
/// thumbnail looks softer than before on the phone it is shown on.
library;

import 'package:flutter/widgets.dart';

/// Physical-pixel decode width for a thumbnail of [width] x [height]
/// logical pixels, or null when the size is not known (unbounded layout),
/// in which case the image is decoded as before.
int? tpThumbnailCacheWidth(
  BuildContext context,
  double width, [
  double? height,
]) {
  final double side = height == null || height < width ? width : height;
  if (!side.isFinite || side <= 0) return null;
  final double ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  return (side * ratio).ceil();
}
