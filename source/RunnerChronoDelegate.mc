import Toybox.Lang;
import Toybox.WatchUi;

class RunnerChronoDelegate extends WatchUi.WatchFaceDelegate {

    private var _view as RunnerChronoView;

    function initialize(view as RunnerChronoView) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    // 화면 길게 누르기(Touch & Hold):
    // - 9시/3시/6시 서브다이얼: 해당 가민 기본 상세 위젯 열기 (Complications.exitTo)
    // - 그 외 영역(중앙/상단 등): 4초간 시침·분침·초침 일시 숨김 (다시 누르면 즉시 복귀)
    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        var coords = clickEvent.getCoordinates();
        if (coords.size() >= 2) {
            return _view.handlePress(coords[0], coords[1]);
        }
        return false;
    }
}
