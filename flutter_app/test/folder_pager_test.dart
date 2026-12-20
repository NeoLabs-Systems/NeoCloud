import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/files/folder_pager.dart';

void main() {
  test('a stale page cannot block or clear the new folder page request', () {
    final pager = FolderPager();
    final first = pager.beginListing();
    pager.listingReady(first);
    final page = pager.beginMore()!;
    expect(pager.loadingMore, isTrue);
    expect(pager.beginMore(), isNull);

    final next = pager.beginListing();
    expect(pager.loadingMore, isFalse);
    pager.listingReady(first);
    expect(pager.beginMore(), isNull);
    pager.listingReady(next);

    final nextPage = pager.beginMore()!;
    expect(pager.finishMore(page), isFalse);
    expect(pager.loadingMore, isTrue);
    expect(pager.finishMore(nextPage), isTrue);
    expect(pager.loadingMore, isFalse);
    expect(pager.beginMore(), next);
  });
}
