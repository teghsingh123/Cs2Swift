// Chrome or Edge, controlled through the DevTools protocol, inside an iPhone app.
// An app cannot start a browser, so "chrome.exe --remote-debugging-port=0" opens a hidden WKWebView instead.
// It writes DevToolsActivePort like Chrome, answers http://127.0.0.1:port/json/list, and a WebSocket to
// ws://127.0.0.1:port/devtools/... talks to it: Page.navigate, Runtime.evaluate, and Network.requestWillBeSent
// for every request the page and its frames make. Commands it does not know get an empty answer.

//## CSDevToolsSession
/// One WebSocket to the in-app browser: what the program sends goes to the browser, its answers wait here.
final class CSDevToolsSession: @unchecked Sendable {
    private let lock = NSLock()
    private var queue = [String]()
    private var waiting = [CheckedContinuation<String?, Never>]()
    private(set) var closed = false
    let handle: (CSDevToolsSession, String) -> Void
    init(_ handle: @escaping (CSDevToolsSession, String) -> Void) { self.handle = handle }

    /// A message for the program.
    func push(_ text: String) {
        lock.lock()
        if closed { lock.unlock(); return }
        if !waiting.isEmpty { let w = waiting.removeFirst(); lock.unlock(); w.resume(returning: text); return }
        queue.append(text)
        lock.unlock()
    }
    /// The next message for the program; nil once the browser is closed.
    func next() async -> String? {
        return await withCheckedContinuation { (c: CheckedContinuation<String?, Never>) in
            lock.lock()
            if !queue.isEmpty { let s = queue.removeFirst(); lock.unlock(); c.resume(returning: s); return }
            if closed { lock.unlock(); c.resume(returning: nil); return }
            waiting.append(c)
            lock.unlock()
        }
    }
    func send(_ text: String) { handle(self, text) }
    func close() {
        lock.lock(); closed = true; let w = waiting; waiting = []; lock.unlock()
        for c in w { c.resume(returning: nil) }
    }
}

//## CSDevTools
#if canImport(WebKit)
import WebKit
#endif
/// The in-app stand-ins for Chrome and Edge, by their DevTools port.
enum CSDevTools {
    /// chrome.exe and msedge.exe "exist" in an iPhone app: starting one opens the in-app browser.
    static func isBrowser(_ file: String) -> Bool {
        let n = ((file.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        return ["chrome", "msedge", "chromium", "google-chrome", "brave"].contains(n)
    }
    #if canImport(WebKit)
    private static let lock = NSLock()
    private static var browsers = [Int: CSBrowser]()
    private static var nextPort = 9222
    static func browser(_ port: Int) -> CSBrowser? { lock.lock(); defer { lock.unlock() }; return browsers[port] }
    static func forget(_ port: Int) { lock.lock(); browsers[port] = nil; lock.unlock() }

    /// Starts the in-app browser with Chrome's command line: --remote-debugging-port, --user-data-dir and a first address.
    static func launch(_ args: [String]) throws -> CSBrowser {
        var port = 0, profile: String? = nil, first = "about:blank"
        for a in args {
            let v = a.split(separator: "=", maxSplits: 1).map(String.init)
            switch v[0].lowercased() {
            case "--remote-debugging-port": port = Int(v.count > 1 ? v[1] : "0") ?? 0
            case "--user-data-dir": profile = v.count > 1 ? v[1].trimmingCharacters(in: CharacterSet(charactersIn: "\"'")) : nil
            default: if !a.hasPrefix("-") { first = a }
            }
        }
        lock.lock()
        if port == 0 { while browsers[nextPort] != nil { nextPort += 1 }; port = nextPort; nextPort += 1 }
        let b = CSBrowser(port)
        browsers[port] = b
        lock.unlock()
        CSDevToolsHTTP.register()
        b.start(first)
        // Chrome writes the port it uses here.
        if let dir = profile {
            let folder = dir.replacingOccurrences(of: "\\", with: "/")
            try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
            try? (String(port) + "\n/devtools/browser/" + b.browserId).write(toFile: folder + "/DevToolsActivePort", atomically: true, encoding: .utf8)
        }
        return b
    }
    /// ws://127.0.0.1:port/devtools/...: a session with the in-app browser, or nil for a real address.
    static func connect(_ url: URL) -> CSDevToolsSession? {
        guard let host = url.host?.lowercased(), ["127.0.0.1", "localhost", "[::1]", "::1"].contains(host), let port = url.port, let b = browser(port), url.path.hasPrefix("/devtools/") else { return nil }
        return b.session()
    }
    #else
    static func launch(_ args: [String]) throws -> AnyObject { throw CSOtherException("This system has no WebKit for the in-app browser.") }
    static func connect(_ url: URL) -> CSDevToolsSession? { return nil }
    #endif
}

//## CSDevToolsHTTP
/// http://127.0.0.1:port/json/list and /json/version of the in-app browser, answered without the network.
final class CSDevToolsHTTP: URLProtocol {
    private static let once: Void = { _ = URLProtocol.registerClass(CSDevToolsHTTP.self) }()
    static func register() { _ = once }
    #if canImport(WebKit)
    private static func browser(_ r: URLRequest) -> CSBrowser? {
        guard let u = r.url, let h = u.host?.lowercased(), ["127.0.0.1", "localhost", "[::1]", "::1"].contains(h), let p = u.port, u.scheme?.lowercased() == "http" else { return nil }
        return CSDevTools.browser(p)
    }
    override class func canInit(with request: URLRequest) -> Bool { return browser(request) != nil }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() {
        guard let url = request.url, let b = CSDevToolsHTTP.browser(request) else { client?.urlProtocol(self, didFailWithError: URLError(.cannotConnectToHost)); return }
        let path = url.path.lowercased()
        var body: Any = [String: Any]()
        if path.hasPrefix("/json/version") { body = b.version() }
        else if path == "/json" || path.hasPrefix("/json/list") { body = [b.target()] }
        else if path.hasPrefix("/json/new") { if let q = url.query, !q.isEmpty { b.load(q.removingPercentEncoding ?? q) }; body = b.target() }
        else if path.hasPrefix("/json/activate") || path.hasPrefix("/json/close") { body = "Target is closing" }
        let data = (try? JSONSerialization.data(withJSONObject: body, options: [.fragmentsAllowed])) ?? Data()
        let answer = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "application/json; charset=UTF-8"])!
        client?.urlProtocol(self, didReceive: answer, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }
    #else
    override class func canInit(with request: URLRequest) -> Bool { return false }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() { }
    #endif
    override func stopLoading() { }
}

//## CSBrowser
#if canImport(WebKit)
import WebKit
#if canImport(UIKit)
import UIKit
#endif
/// The in-app browser: a hidden WKWebView that answers DevTools commands.
final class CSBrowser: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, @unchecked Sendable {
    let port: Int
    let browserId = UUID().uuidString.lowercased()
    let targetId = UUID().uuidString.replacingOccurrences(of: "-", with: "").uppercased()
    private var web: WKWebView?
    /// Windows the page opened (window.open, target=_blank): hidden too, and their requests are reported.
    private var popups = [WKWebView]()
    private let lock = NSLock()
    private var sessions = [CSDevToolsSession]()
    private var url = "about:blank", title = ""
    private var nextRequest = 1000
    private var navigation: (session: CSDevToolsSession, id: Any, sessionId: String?)?
    private var closed = false

    init(_ port: Int) { self.port = port }

    /// Every request of the page and its frames, reported to the app: fetch, XMLHttpRequest, WebSocket and loaded resources.
    private static let watch = """
    (function () {
      if (window.__csWatch) return; window.__csWatch = true;
      var post = function (u, type, method) {
        try { window.webkit.messageHandlers.csNetwork.postMessage({ url: String(new URL(String(u), location.href)), type: type, method: method || 'GET' }); } catch (e) { }
      };
      var f = window.fetch;
      if (f) window.fetch = function (input, options) {
        try { post(typeof input === 'string' || input instanceof URL ? input : input.url, 'Fetch', (options && options.method) || (input && input.method)); } catch (e) { }
        return f.apply(this, arguments);
      };
      var open = XMLHttpRequest.prototype.open;
      XMLHttpRequest.prototype.open = function (method, u) { post(u, 'XHR', method); return open.apply(this, arguments); };
      var W = window.WebSocket;
      if (W) {
        var S = function (u, protocols) { post(u, 'WebSocket'); return protocols === undefined ? new W(u) : new W(u, protocols); };
        S.prototype = W.prototype; S.CONNECTING = 0; S.OPEN = 1; S.CLOSING = 2; S.CLOSED = 3;
        window.WebSocket = S;
      }
      var beacon = navigator.sendBeacon;
      if (beacon) navigator.sendBeacon = function (u) { post(u, 'Ping', 'POST'); return beacon.apply(navigator, arguments); };
      try {
        new PerformanceObserver(function (list) {
          list.getEntries().forEach(function (e) {
            var t = e.initiatorType;
            post(e.name, t === 'xmlhttprequest' ? 'XHR' : t === 'fetch' ? 'Fetch' : t === 'script' ? 'Script' : t === 'img' ? 'Image' : t === 'css' || t === 'link' ? 'Stylesheet' : t === 'video' || t === 'audio' ? 'Media' : 'Other');
          });
        }).observe({ type: 'resource', buffered: true });
      } catch (e) { }
    })();
    """

    /// Makes the web view; WebKit wants the main thread.
    func start(_ first: String) {
        CSBrowser.onMain {
            let config = WKWebViewConfiguration()
            config.websiteDataStore = .nonPersistent()
            config.defaultWebpagePreferences.preferredContentMode = .desktop
            config.mediaTypesRequiringUserActionForPlayback = []
            #if canImport(UIKit)
            config.allowsInlineMediaPlayback = true
            #endif
            config.userContentController.add(self, name: "csNetwork")
            config.userContentController.addUserScript(WKUserScript(source: CSBrowser.watch, injectionTime: .atDocumentStart, forMainFrameOnly: false))
            let w = WKWebView(frame: CGRect(x: 0, y: 0, width: 1280, height: 800), configuration: config)
            w.navigationDelegate = self
            w.uiDelegate = self
            #if canImport(UIKit)
            // In a window, but too small to see: pages and their timers run as in a visible browser.
            let holder = UIView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
            holder.clipsToBounds = true
            holder.isUserInteractionEnabled = false
            holder.addSubview(w)
            let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.windows.first }.first
            window?.addSubview(holder)
            window?.sendSubviewToBack(holder)
            #endif
            self.web = w
            if first != "about:blank", let u = URL(string: first) { w.load(URLRequest(url: u)) }
        }
    }
    static func onMain(_ work: @escaping () -> Void) {
        if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
    }

    func version() -> [String: Any] {
        return ["Browser": "Chrome/120.0.0.0 (in-app WebKit)", "Protocol-Version": "1.3", "User-Agent": "Mozilla/5.0 (Macintosh) AppleWebKit/605.1.15 (KHTML, like Gecko)",
                "V8-Version": "", "WebKit-Version": "605.1.15", "webSocketDebuggerUrl": "ws://127.0.0.1:" + String(port) + "/devtools/browser/" + browserId]
    }
    func target() -> [String: Any] {
        lock.lock(); defer { lock.unlock() }
        return ["description": "", "devtoolsFrontendUrl": "", "id": targetId, "title": title, "type": "page", "url": url,
                "webSocketDebuggerUrl": "ws://127.0.0.1:" + String(port) + "/devtools/page/" + targetId]
    }
    func session() -> CSDevToolsSession {
        let s = CSDevToolsSession { [weak self] s, text in self?.command(s, text) }
        lock.lock(); sessions.append(s); lock.unlock()
        return s
    }
    func load(_ address: String) {
        guard let u = URL(string: address) else { return }
        CSBrowser.onMain { self.web?.load(URLRequest(url: u)) }
    }

    /// Sends an event to every session.
    private func event(_ method: String, _ params: [String: Any]) {
        lock.lock(); let all = sessions; lock.unlock()
        guard let data = try? JSONSerialization.data(withJSONObject: ["method": method, "params": params]), let text = String(data: data, encoding: .utf8) else { return }
        for s in all { s.push(text) }
    }
    private func reply(_ s: CSDevToolsSession, _ id: Any, _ sessionId: String?, result: [String: Any]? = nil, error: String? = nil) {
        var m: [String: Any] = ["id": id]
        if let e = error { m["error"] = ["code": -32000, "message": e] } else { m["result"] = result ?? [String: Any]() }
        if let sid = sessionId { m["sessionId"] = sid }
        guard let data = try? JSONSerialization.data(withJSONObject: m), let text = String(data: data, encoding: .utf8) else { return }
        s.push(text)
    }
    private var now: Double { return Date().timeIntervalSince1970 }

    /// One DevTools command from the program.
    private func command(_ s: CSDevToolsSession, _ text: String) {
        guard let m = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any], let id = m["id"], let method = m["method"] as? String else { return }
        let p = m["params"] as? [String: Any] ?? [:], sid = m["sessionId"] as? String
        switch method {
        case "Page.navigate":
            guard let address = p["url"] as? String, let u = URL(string: address) else { reply(s, id, sid, error: "Cannot navigate to invalid URL"); return }
            lock.lock(); navigation = (s, id, sid); lock.unlock()
            CSBrowser.onMain {
                guard let w = self.web else { return }
                w.load(URLRequest(url: u))
                // The answer comes when the page starts to arrive, or fails.
            }
        case "Page.reload": CSBrowser.onMain { self.web?.reload() }; reply(s, id, sid)
        case "Page.stopLoading": CSBrowser.onMain { self.web?.stopLoading() }; reply(s, id, sid)
        case "Runtime.evaluate", "Runtime.callFunctionOn":
            var code = p["expression"] as? String ?? ""
            if method == "Runtime.callFunctionOn", let f = p["functionDeclaration"] as? String { code = "(" + f + ")()" }
            let wait = p["awaitPromise"] as? Bool ?? false
            CSBrowser.onMain {
                guard let w = self.web else { self.reply(s, id, sid, error: "The browser was closed."); return }
                let done: (Result<Any, Error>) -> Void = { r in
                    switch r {
                    case .success(let v): self.reply(s, id, sid, result: ["result": CSBrowser.remote(v)])
                    case .failure(let e):
                        let message = (e as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String ?? e.localizedDescription
                        if message.contains("unsupported type") { self.reply(s, id, sid, result: ["result": ["type": "undefined"]]); return }
                        self.reply(s, id, sid, result: ["result": ["type": "object", "subtype": "error", "description": message],
                                                        "exceptionDetails": ["exceptionId": 1, "text": "Uncaught", "lineNumber": 0, "columnNumber": 0, "exception": ["type": "object", "subtype": "error", "description": message]]])
                    }
                }
                if wait { w.callAsyncJavaScript("return await (" + code + ")", arguments: [:], in: nil, in: .page) { done($0.map { $0 as Any }) } }
                else { w.evaluateJavaScript(code) { v, e in if let e = e { done(.failure(e)) } else { done(.success(v ?? NSNull())) } } }
            }
        case "Target.getTargets":
            reply(s, id, sid, result: ["targetInfos": [["targetId": targetId, "type": "page", "title": title, "url": url, "attached": true]]])
        case "Target.attachToTarget":
            reply(s, id, sid, result: ["sessionId": targetId])
        case "Target.createTarget":
            if let a = p["url"] as? String { load(a) }
            reply(s, id, sid, result: ["targetId": targetId])
        case "Browser.getVersion":
            let v = version()
            reply(s, id, sid, result: ["protocolVersion": "1.3", "product": v["Browser"] ?? "", "revision": "", "userAgent": v["User-Agent"] ?? "", "jsVersion": ""])
        case "Browser.close", "Target.closeTarget":
            reply(s, id, sid, result: method == "Target.closeTarget" ? ["success": true] : nil)
            close()
        case "Network.getResponseBody":
            reply(s, id, sid, error: "No resource with given identifier found")
        default:
            // Network.enable, Page.enable, Target.setAutoAttach and the like: nothing to change.
            reply(s, id, sid)
        }
    }

    /// A JavaScript value as DevTools describes it.
    static func remote(_ v: Any) -> [String: Any] {
        switch v {
        case is NSNull: return ["type": "object", "subtype": "null", "value": NSNull()]
        case let n as NSNumber:
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return ["type": "boolean", "value": n.boolValue] }
            return ["type": "number", "value": n, "description": n.stringValue]
        case let s as String: return ["type": "string", "value": s]
        case let a as [Any]: return ["type": "object", "subtype": "array", "value": a, "description": "Array(" + String(a.count) + ")"]
        case let d as [String: Any]: return ["type": "object", "value": d, "description": "Object"]
        default: return ["type": "undefined"]
        }
    }

    private func request(_ address: String, _ type: String, _ method: String, main: Bool) {
        lock.lock(); nextRequest += 1; let rid = String(nextRequest); if main { url = address }; lock.unlock()
        event("Network.requestWillBeSent", ["requestId": rid, "loaderId": rid, "documentURL": url, "frameId": targetId, "type": type,
                                            "request": ["url": address, "method": method, "headers": [String: Any]()], "timestamp": now, "wallTime": now, "initiator": ["type": "other"]])
    }

    // ---- what the page does ----

    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let m = message.body as? [String: Any], let u = m["url"] as? String, u.hasPrefix("http") || u.hasPrefix("ws") else { return }
        request(u, m["type"] as? String ?? "Other", m["method"] as? String ?? "GET", main: false)
    }
    func webView(_ w: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let u = action.request.url?.absoluteString, u.hasPrefix("http") {
            request(u, "Document", action.request.httpMethod ?? "GET", main: action.targetFrame?.isMainFrame ?? false)
        }
        decisionHandler(.allow)
    }
    func webView(_ w: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        if let r = response.response as? HTTPURLResponse, let u = r.url?.absoluteString {
            lock.lock(); nextRequest += 1; let rid = String(nextRequest); lock.unlock()
            var headers = [String: Any]()
            for (k, v) in r.allHeaderFields { headers[CS.str(k)] = CS.str(v) }
            event("Network.responseReceived", ["requestId": rid, "loaderId": rid, "frameId": targetId, "type": "Document", "timestamp": now,
                                               "response": ["url": u, "status": r.statusCode, "statusText": HTTPURLResponse.localizedString(forStatusCode: r.statusCode), "headers": headers, "mimeType": r.mimeType ?? ""]])
        }
        decisionHandler(.allow)
    }
    /// A new window, as Chrome would open a new tab. Its user script and message handler come with the configuration.
    func webView(_ w: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = action.request.url?.absoluteString, u.hasPrefix("http") { request(u, "Document", action.request.httpMethod ?? "GET", main: false) }
        let v = WKWebView(frame: w.frame, configuration: configuration)
        v.navigationDelegate = self
        v.uiDelegate = self
        w.superview?.addSubview(v)
        popups.append(v)
        return v
    }
    func webViewDidClose(_ w: WKWebView) {
        guard w !== web else { return }
        w.removeFromSuperview()
        popups.removeAll { $0 === w }
    }
    func webView(_ w: WKWebView, didCommit n: WKNavigation!) {
        guard w === web else { return }
        lock.lock(); let nav = navigation; navigation = nil; url = w.url?.absoluteString ?? url; lock.unlock()
        if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId, "loaderId": targetId]) }
        event("Page.frameNavigated", ["frame": ["id": targetId, "loaderId": targetId, "url": url, "securityOrigin": "", "mimeType": "text/html"]])
    }
    func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
        guard w === web else { return }
        lock.lock(); title = w.title ?? ""; url = w.url?.absoluteString ?? url; lock.unlock()
        event("Page.domContentEventFired", ["timestamp": now])
        event("Page.loadEventFired", ["timestamp": now])
    }
    func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { if w === web { failed(e) } }
    func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { if w === web { failed(e) } }
    private func failed(_ e: Error) {
        lock.lock(); let nav = navigation; navigation = nil; lock.unlock()
        if (e as NSError).code == NSURLErrorCancelled { if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId]) }; return }
        if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId, "errorText": "net::ERR_FAILED (" + e.localizedDescription + ")"]) }
    }

    /// Ends the browser: its sessions get a Close.
    func close() {
        lock.lock(); if closed { lock.unlock(); return }; closed = true; let all = sessions; sessions = []; lock.unlock()
        for s in all { s.close() }
        CSDevTools.forget(port)
        CSBrowser.onMain {
            for p in self.popups { p.stopLoading(); p.removeFromSuperview() }
            self.popups = []
            self.web?.stopLoading()
            self.web?.configuration.userContentController.removeScriptMessageHandler(forName: "csNetwork")
            #if canImport(UIKit)
            self.web?.superview?.removeFromSuperview()
            #endif
            self.web = nil
        }
    }
}
#endif
