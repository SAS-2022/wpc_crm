import 'dart:js_interop';

// Functions defined in web/wa_signup.js.
@JS('wpcWaSignupLoad')
external JSPromise<JSAny?> _load(JSString appId, JSString graphVersion);

@JS('wpcWaSignupReady')
external JSBoolean _ready();

@JS('wpcWaSignupStart')
external JSPromise<JSString> _start(JSString configId, JSBoolean coexistence);

/// Loads Meta's SDK (once).
Future<void> loadWaSignup(String appId, String graphVersion) async {
  await _load(appId.toJS, graphVersion.toJS).toDart;
}

bool waSignupReady() => _ready().toDart;

/// Opens the pop-up; answers the JSON string from wa_signup.js.
Future<String> startWaSignup(String configId, bool coexistence) async =>
    (await _start(configId.toJS, coexistence.toJS).toDart).toDart;
