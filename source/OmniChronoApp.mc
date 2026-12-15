import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class OmniChronoApp extends Application.AppBase {

    private var _view as OmniChronoView?;

    function initialize() {
        AppBase.initialize();
    }

    function onStop(state as Dictionary?) as Void {
        if (_view != null) {
            _view.shutdown();
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new OmniChronoView();
        _view = view;
        return [ view, new OmniChronoDelegate(view) ];
    }

    function onSettingsChanged() as Void {
        if (_view != null) {
            _view.reloadSettings();
        }
        WatchUi.requestUpdate();
    }

    // 사이드로드 상태에서도 시계에서 직접 설정 변경 가능
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [ new SettingsMenu(), new SettingsMenuDelegate() ];
    }
}
