import WebKit

// How the app and the page talk.
//
// App -> page: a small user script joins the page's BroadcastChannel (the
// same protocol the control window uses, see public/remote.js), so the app
// can send actions and settings without the page knowing about it.
//
// Page -> app: `webkit.messageHandlers.followspot.postMessage({type, ...})`,
// which resolves with a reply. public/native.js wraps it; in a browser it's
// absent and the app-only features stay hidden.
final class Bridge: NSObject, WKScriptMessageHandlerWithReply {
  typealias Handler = (_ type: String, _ body: [String: Any]) throws -> Any?
  private let handler: Handler

  init(handler: @escaping Handler) {
    self.handler = handler
  }

  // Relays listening on/off (for keeping the display awake) and Mirror and
  // Camera (for the Prompter menu's checkmarks), and exposes
  // followspotApp.send(message) to native code.
  static let userScript = WKUserScript(
    source: """
      (() => {
        const channel = new BroadcastChannel("followspot");
        const post = (message) => window.webkit.messageHandlers.followspot.postMessage(message).catch(() => {});
        let listening = null;
        let view = null;
        channel.addEventListener("message", ({ data }) => {
          if (data?.type !== "state") return;
          if (data.listening !== listening) {
            listening = data.listening;
            post({ type: "listening", on: listening });
          }
          const mirror = data.settings?.mirror === true;
          const camera = data.settings?.camera === true;
          if (view?.mirror !== mirror || view?.camera !== camera) {
            view = { mirror, camera };
            post({ type: "view", mirror, camera });
          }
        });
        window.followspotApp = { send: (message) => channel.postMessage(message) };
      })();
      """,
    injectionTime: .atDocumentEnd, forMainFrameOnly: true)

  func install(in controller: WKUserContentController) {
    controller.addUserScript(Self.userScript)
    controller.addScriptMessageHandler(self, contentWorld: .page, name: "followspot")
  }

  func userContentController(
    _ controller: WKUserContentController, didReceive message: WKScriptMessage,
    replyHandler: @escaping (Any?, String?) -> Void
  ) {
    // Only our own page on the local server gets the bridge.
    guard message.frameInfo.securityOrigin.host == "127.0.0.1",
      let body = message.body as? [String: Any], let type = body["type"] as? String
    else { return replyHandler(nil, "Not allowed") }
    do {
      let value = try handler(type, body) ?? NSNull()
      // WebKit silently drops a reply it can't convert (the page's promise
      // then never settles), so check first and fail loudly instead.
      guard JSONSerialization.isValidJSONObject([value]) else {
        return replyHandler(nil, "Followspot sent an invalid reply to \(type).")
      }
      replyHandler(value, nil)
    } catch {
      replyHandler(nil, error.localizedDescription)
    }
  }
}
