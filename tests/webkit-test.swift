// Checks text editing in the Safari engine (WKWebView) with real key presses, in a hidden window.
// Usage: swiftc -O tests/webkit-test.swift -o /tmp/wk -framework Cocoa -framework WebKit && /tmp/wk "$PWD/docs/index.html"
// Expect REPLACED: Tickets cost 5 pounds each.  and  AFTER2: ...plan. Thanks!
import Cocoa
import WebKit
let html = URL(fileURLWithPath: CommandLine.arguments[1])
class D: NSObject, NSApplicationDelegate, WKNavigationDelegate {
  var w: NSWindow!; var v: WKWebView!
  func js(_ s: String, _ k: @escaping (Any?) -> Void) { v.evaluateJavaScript(s) { r, e in if let e = e { print("JSERR", e) }; k(r) } }
  func after(_ t: Double, _ f: @escaping () -> Void) { DispatchQueue.main.asyncAfter(deadline: .now() + t, execute: f) }
  func applicationDidFinishLaunching(_ n: Notification) {
    w = NSWindow(contentRect: NSRect(x: -5000, y: -5000, width: 1180, height: 860), styleMask: [.borderless], backing: .buffered, defer: false)
    let c = WKWebViewConfiguration(); c.userContentController.addUserScript(WKUserScript(source: "addEventListener(\"error\",e=>console.log(e.message));window.__errs=[];addEventListener(\"unhandledrejection\",e=>__errs.push(String(e.reason)));addEventListener(\"error\",e=>__errs.push(e.message))", injectionTime: .atDocumentStart, forMainFrameOnly: true)); v = WKWebView(frame: w.contentView!.bounds, configuration: c); v.navigationDelegate = self; v.perform(Selector(("_setWindowOcclusionDetectionEnabled:")), with: false); w.contentView!.addSubview(v); w.orderFrontRegardless(); w.setFrameOrigin(NSPoint(x: -5000, y: -5000))
    v.loadFileURL(html, allowingReadAccessTo: html.deletingLastPathComponent())
  }
  func click(_ x: Double, _ y: Double) {
    let p = NSPoint(x: x, y: 860 - y)
    for t in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
      let e = NSEvent.mouseEvent(with: t, location: p, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
      if t == .leftMouseDown { v.mouseDown(with: e) } else { v.mouseUp(with: e) }
    }
  }
  func type(_ s: String) {
    for ch in s { let c = String(ch)
      for t in [NSEvent.EventType.keyDown, .keyUp] {
        let e = NSEvent.keyEvent(with: t, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, characters: c, charactersIgnoringModifiers: c, isARepeat: false, keyCode: 0)!
        if t == .keyDown { v.keyDown(with: e) } else { v.keyUp(with: e) } } }
  }
  func key(_ code: UInt16, _ ch: String) {
    for t in [NSEvent.EventType.keyDown, .keyUp] {
      let e = NSEvent.keyEvent(with: t, location: .zero, modifierFlags: [.function], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, characters: ch, charactersIgnoringModifiers: ch, isARepeat: false, keyCode: code)!
      if t == .keyDown { v.keyDown(with: e) } else { v.keyUp(with: e) } }
  }
  let pos = "(i=>{const r=document.querySelectorAll('.run')[i];r.scrollIntoView({block:'center'});const b=r.getBoundingClientRect();return [b.left+b.width*%F,b.top+b.height/2,document.querySelectorAll('.run').length]})(%d)"
  func edit(_ i: Int, _ frac: Double, then: @escaping () -> Void) {
    js("setTool('edit')") { _ in
      self.js(String(format: self.pos, frac, i)) { r in
        print("POS", r ?? "nil"); guard let a = r as? [Double] else { NSApp.terminate(nil); return }; self.click(a[0], a[1]); self.after(0.6, then) } }
  }
  func webView(_ wv: WKWebView, didFinish n: WKNavigation!) {
    w.makeFirstResponder(v)
    js("document.querySelector('#bSample').click()") { _ in
      self.after(5) { self.js("JSON.stringify({runs:document.querySelectorAll(\".run\").length,fname:document.querySelector(\"#fname\")?.textContent,tl:document.querySelectorAll(\".tl\").length,canv:document.querySelectorAll(\"canvas\").length,vis:document.visibilityState,errs:__errs,w:innerWidth})") { s in print("STATE", s ?? "nil") }
        self.edit(5, 0.5) {
          self.js("[document.activeElement.className, getSelection().toString().length, getSelection().anchorOffset]") { r0 in
            print("FOCUSED", r0 ?? "nil")
            self.type("Tickets cost 5 pounds each."); self.after(0.5) {
              self.js("document.activeElement.textContent") { r in print("REPLACED:", r ?? "nil")
                self.js("document.activeElement.blur(); setTool('select')") { _ in
                  self.edit(6, 0.98) {
                    self.js("document.activeElement.textContent") { o in print("ORIGINAL2:", o ?? "nil")
                      self.key(124, String(UnicodeScalar(NSRightArrowFunctionKey)!)); self.after(0.5) { self.js("[document.activeElement.className, getSelection().anchorOffset, getSelection().anchorNode?.nodeName, getSelection().isCollapsed]") { q in print("AFTERARROW", q ?? "nil"); self.type(" Thanks!") } }; self.after(1.2) {
                        self.js("document.activeElement.textContent") { r2 in print("AFTER2:", r2 ?? "nil"); NSApp.terminate(nil) } } } } } } } } } } }
  }
}
let app = NSApplication.shared; app.setActivationPolicy(.prohibited); let d = D(); app.delegate = d
DispatchQueue.main.asyncAfter(deadline: .now() + 60) { print("TIMEOUT"); exit(1) }
app.run()
