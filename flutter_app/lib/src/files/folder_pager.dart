/// Couples a folder cursor to the listing (including its sort) that issued
/// it. Replacing the listing makes both successes and failures from the
/// previous page request obsolete.
class FolderPager {
  int _generation = 0;
  bool _ready = false;
  bool _loadingMore = false;

  bool get loadingMore => _loadingMore;
  bool isCurrent(int generation) => generation == _generation;

  int beginListing() {
    _ready = false;
    _loadingMore = false;
    return ++_generation;
  }

  void listingReady(int generation) {
    if (isCurrent(generation)) _ready = true;
  }

  int? beginMore() {
    if (!_ready || _loadingMore) return null;
    _loadingMore = true;
    return _generation;
  }

  bool finishMore(int generation) {
    if (!isCurrent(generation) || !_loadingMore) return false;
    _loadingMore = false;
    return true;
  }
}
