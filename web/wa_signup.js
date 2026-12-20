// Meta's WhatsApp Embedded Signup for WPC CRM (2026-12-20).
// The Dart side (lib/features/whatsapp/wa_signup_web.dart) calls
//   wpcWaSignupLoad(appId, graphVersion)  once the dialog opens (loads Meta's SDK), then
//   wpcWaSignupStart(configId, coexistence) straight from the button press (the pop-up
//   must open inside the click, or the browser blocks it).
// Start returns a Promise of a JSON string:
//   {code, wabaId, phoneNumberId, businessId, event}  finished
//   {cancelled: true, step}                           closed / cancelled
//   {error}                                           Meta reported an error
(function () {
  let sdk = null;
  let session = null;

  // Meta posts the sign-up result (ids, or where it was cancelled) to this page.
  window.addEventListener('message', (e) => {
    if (typeof e.origin !== 'string' || !/(^|\.)facebook\.com$/.test(new URL(e.origin).hostname)) return;
    let data;
    try { data = typeof e.data === 'string' ? JSON.parse(e.data) : e.data; } catch (_) { return; }
    if (!data || data.type !== 'WA_EMBEDDED_SIGNUP') return;
    session = data;
  });

  window.wpcWaSignupLoad = function (appId, graphVersion) {
    if (sdk) return sdk;
    sdk = new Promise((resolve, reject) => {
      window.fbAsyncInit = function () {
        window.FB.init({ appId: String(appId), autoLogAppEvents: true, xfbml: false, version: String(graphVersion) });
        resolve(true);
      };
      const s = document.createElement('script');
      s.src = 'https://connect.facebook.net/en_US/sdk.js';
      s.async = true;
      s.defer = true;
      s.crossOrigin = 'anonymous';
      s.onerror = () => { sdk = null; reject(new Error('Could not load Meta\'s sign-up. Check the connection or an ad blocker.')); };
      document.head.appendChild(s);
    });
    return sdk;
  };

  window.wpcWaSignupReady = function () {
    return !!(window.FB && window.FB.login);
  };

  window.wpcWaSignupStart = function (configId, coexistence) {
    session = null;
    return new Promise((resolve) => {
      if (!window.FB) { resolve(JSON.stringify({ error: 'Meta\'s sign-up is not loaded yet.' })); return; }
      const extras = { setup: {}, sessionInfoVersion: '3' };
      if (coexistence) extras.featureType = 'whatsapp_business_app_onboarding';
      window.FB.login((response) => {
        const code = response && response.authResponse && response.authResponse.code;
        // The session message can arrive just after the login callback.
        const finish = () => {
          const s = session || {};
          const d = s.data || {};
          const ev = String(s.event || '');
          if (code) {
            resolve(JSON.stringify({
              code, event: ev, wabaId: d.waba_id || '', phoneNumberId: d.phone_number_id || '', businessId: d.business_id || '',
            }));
          } else if (ev === 'ERROR' || d.error_message) {
            resolve(JSON.stringify({ error: d.error_message || 'Meta reported an error during the sign-up.' }));
          } else {
            resolve(JSON.stringify({ cancelled: true, step: d.current_step || '' }));
          }
        };
        if (session || !code) setTimeout(finish, session ? 0 : 1500);
        else setTimeout(finish, 1500);
      }, {
        config_id: String(configId),
        response_type: 'code',
        override_default_response_type: true,
        extras,
      });
    });
  };
})();
