//
//  WebViewRepresentable.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI
import WebKit

struct WebViewRepresentable: UIViewRepresentable {

    let url: URL
    var initialScrollPosition: Double = 0
    var initialElementIndex: Int = -1
    var onScroll: ((Double, Int) -> Void)? = nil
    var onDidRestore: ((Bool) -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.navigationDelegate = context.coordinator
        webView.scrollView.delegate = context.coordinator

        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        context.coordinator.parent = self
    }

    static let detectElementJS = """
    (function() {
        var selectors = 'p, h1, h2, h3, h4, h5, h6, li, blockquote, td, figcaption, article > div, section > div';
        var allEls = Array.from(document.querySelectorAll(selectors));
        allEls = allEls.filter(function(el) {
            var r = el.getBoundingClientRect();
            return r.height > 10 && el.innerText && el.innerText.trim().length > 5;
        });
        if (allEls.length === 0) return JSON.stringify({index: -1, scrollY: window.scrollY});
        var viewportTop = 120;
        var bestIdx = 0;
        var bestDist = Infinity;
        for (var i = 0; i < allEls.length; i++) {
            var r = allEls[i].getBoundingClientRect();
            var dist = Math.abs(r.top - viewportTop);
            if (dist < bestDist) {
                bestDist = dist;
                bestIdx = i;
            }
        }
        return JSON.stringify({index: bestIdx, scrollY: window.scrollY});
    })();
    """

    static func restoreAndHighlightJS(elementIndex: Int, scrollY: Double) -> String {
        return """
        (function() {
            var selectors = 'p, h1, h2, h3, h4, h5, h6, li, blockquote, td, figcaption, article > div, section > div';
            var allEls = Array.from(document.querySelectorAll(selectors));
            allEls = allEls.filter(function(el) {
                var r = el.getBoundingClientRect();
                return r.height > 10 && el.innerText && el.innerText.trim().length > 5;
            });
            var idx = \(elementIndex);
            if (idx >= 0 && idx < allEls.length) {
                var el = allEls[idx];
                el.scrollIntoView({behavior: 'instant', block: 'center'});
                var origBg = el.style.backgroundColor || '';
                var origTrans = el.style.transition || '';
                var origBr = el.style.borderRadius || '';
                el.style.transition = 'background-color 0.3s ease-in';
                el.style.backgroundColor = 'rgba(255, 183, 77, 0.35)';
                el.style.borderRadius = '6px';
                setTimeout(function() {
                    el.style.transition = 'background-color 1.8s ease-out';
                    el.style.backgroundColor = origBg;
                    setTimeout(function() {
                        el.style.transition = origTrans;
                        el.style.borderRadius = origBr;
                    }, 2000);
                }, 1200);
                return JSON.stringify({restored: true});
            } else {
                window.scrollTo(0, \(scrollY));
                return JSON.stringify({restored: false});
            }
        })();
        """
    }

    class Coordinator: NSObject, WKNavigationDelegate, UIScrollViewDelegate {
        var parent: WebViewRepresentable
        private var hasRestoredInitialScroll = false
        private var scrollDebounceTimer: Timer?

        init(parent: WebViewRepresentable) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let needsRestore = parent.initialScrollPosition > 0 || parent.initialElementIndex >= 0
            guard !hasRestoredInitialScroll, needsRestore else {
                parent.onDidRestore?(false)
                return
            }
            hasRestoredInitialScroll = true

            let elementIdx = parent.initialElementIndex
            let scrollY = parent.initialScrollPosition

            if scrollY > 0 {
                webView.scrollView.setContentOffset(CGPoint(x: 0, y: scrollY), animated: false)
            }

            let restoreJS = Self.buildRestoreJS(elementIndex: elementIdx, scrollY: scrollY)

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self, weak webView] in
                guard let webView = webView else { return }
                webView.evaluateJavaScript(restoreJS) { _, _ in
                    self?.parent.onDidRestore?(true)
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak webView] in
                guard let webView = webView else { return }
                webView.evaluateJavaScript(Self.buildReanchorJS(elementIndex: elementIdx), completionHandler: nil)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak webView] in
                guard let webView = webView else { return }
                webView.evaluateJavaScript(Self.buildReanchorJS(elementIndex: elementIdx), completionHandler: nil)
            }
        }

        private static func buildReanchorJS(elementIndex: Int) -> String {
            return """
            (function() {
                var selectors = 'p, h1, h2, h3, h4, h5, h6, li, blockquote, td, figcaption, article > div, section > div';
                var allEls = Array.from(document.querySelectorAll(selectors));
                allEls = allEls.filter(function(el) {
                    var r = el.getBoundingClientRect();
                    return r.height > 10 && el.innerText && el.innerText.trim().length > 5;
                });
                var idx = \(elementIndex);
                if (idx >= 0 && idx < allEls.length) {
                    allEls[idx].scrollIntoView({behavior: 'instant', block: 'center'});
                }
            })();
            """
        }

        private static func buildRestoreJS(elementIndex: Int, scrollY: Double) -> String {
            return WebViewRepresentable.restoreAndHighlightJS(elementIndex: elementIndex, scrollY: scrollY)
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            let offsetY = scrollView.contentOffset.y
            guard offsetY >= 0 else { return }

            scrollDebounceTimer?.invalidate()
            scrollDebounceTimer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: false) { [weak self, weak scrollView] _ in
                guard let scrollView = scrollView,
                      let webView = scrollView.superview as? WKWebView else { return }
                self?.detectCurrentElement(in: webView)
            }
        }

        private func detectCurrentElement(in webView: WKWebView) {
            webView.evaluateJavaScript(WebViewRepresentable.detectElementJS) { [weak self] result, _ in
                guard let jsonString = result as? String,
                      let data = jsonString.data(using: .utf8),
                      let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let index = dict["index"] as? Int,
                      let scrollY = dict["scrollY"] as? Double else { return }
                DispatchQueue.main.async {
                    self?.parent.onScroll?(scrollY, index)
                }
            }
        }
    }
}
