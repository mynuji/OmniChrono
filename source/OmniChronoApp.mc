import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;

class OmniChronoApp extends Application.AppBase {

    private static const DEV_NAME    = "myjunu@naver.com";
    private static const APP_VERSION = "1.2.0";
    private static const DEV_WEBSITE = "https://github.com/mynuji/OmniChrono";

    private var _view as OmniChronoView?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        syncAboutProperties();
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
        syncAboutProperties();
        if (_view != null) {
            _view.reloadSettings();
        }
        WatchUi.requestUpdate();
    }

    // 사이드로드 상태에서도 시계에서 직접 설정 변경 가능 (컬러 AMOLED/MIP 69기종)
    (:iconMenu)
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        var menu = new SettingsMenu();
        return [ menu, new SettingsMenuDelegate(menu) ];
    }

    // 64KB 모노크롬 Instinct 3기종은 워치페이스 RAM 한도 확보를 위해 Garmin Connect 앱 설정 사용
    (:noIconMenu)
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return null;
    }

    // 앱 업데이트 시 구버전에 저장된 About 메타데이터(버전/GitHub URL 등)를 최신 값으로 동기화
    private function syncAboutProperties() as Void {
        syncStringProp("DevName", DEV_NAME);
        syncStringProp("AppVersion", APP_VERSION);
        syncStringProp("DevWebsite", DEV_WEBSITE);
    }

    private function syncStringProp(key as String, expected as String) as Void {
        try {
            var cur = Properties.getValue(key);
            if (!(cur instanceof String) || !cur.equals(expected)) {
                Properties.setValue(key, expected);
            }
        } catch (ex) {
        }
    }
}
