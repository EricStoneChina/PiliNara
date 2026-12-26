import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/utils/storage_pref.dart';

class RcmdController extends CommonListController {
  late bool enableSaveLastData = Pref.enableSaveLastData;
  late final bool appRcmd = Pref.appRcmd;
  bool _refreshRequested = false;

  int? lastRefreshAt;
  late bool savedRcmdTip = Pref.savedRcmdTip;

  @override
  bool get isEnd => false;

  @override
  void onInit() {
    super.onInit();
    page = 0;
    queryData();
  }

  Future<LoadingState> fetchPage(int freshIdx) {
    return appRcmd
        ? VideoHttp.rcmdVideoListApp(freshIdx: freshIdx)
        : VideoHttp.rcmdVideoList(freshIdx: freshIdx, ps: 20);
  }

  @override
  Future<LoadingState> customGetData() async {
    final freshIdx = _refreshRequested ? 0 : page;
    _refreshRequested = false;
    try {
      return await fetchPage(freshIdx);
    } catch (error) {
      return Error(error.toString());
    }
  }

  @override
  bool customHandleResponse(bool isRefresh, Success response) {
    // The base controller increments page after accepting the list.
    if (isRefresh) {
      page = 0;
      lastRefreshAt = null;
    }
    return false;
  }

  @override
  bool handleError(String? errMsg) {
    return enableSaveLastData && loadingState.value is Success;
  }

  @override
  void handleListResponse(List dataList) {
    if (enableSaveLastData && page == 0) {
      if (loadingState.value case Success(:final response)) {
        if (response != null && response.isNotEmpty) {
          if (savedRcmdTip) {
            lastRefreshAt = dataList.length;
          }
          if (response.length > 200) {
            dataList.addAll(response.take(50));
          } else {
            dataList.addAll(response);
          }
        }
      }
    }
  }

  @override
  Future<void> onRefresh() {
    if (isLoading) return Future.value();
    _refreshRequested = true;
    return queryData();
  }
}
