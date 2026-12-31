// Our own start file, because Flutter's default one removes any service
// worker it finds, which would delete the offline copy of the app (sw.js).
{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load();
