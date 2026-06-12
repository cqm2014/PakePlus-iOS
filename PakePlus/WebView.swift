//
//  WebView.swift
//  PakePlus
//
//  Created by Song on 2025/3/30.
//

import SwiftUI
import WebKit

enum JSLoadError: Error, LocalizedError {
    case fileNotFound(String)
    case readFailed(String, Error)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let name):
            return "Could not find \(name).js in bundle"
        case .readFailed(let name, let underlying):
            return "Error loading \(name).js: \(underlying.localizedDescription)"
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    let debug = false
    @Binding var navigationError: Error?

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator

        // debug script
        if debug {
            do {
                let debugScript = try WebView.loadJSFile(named: "vConsole")
                let fullScript = debugScript + "\nvar vConsole = new window.VConsole();"
                let userScript = WKUserScript(
                    source: fullScript,
                    injectionTime: .atDocumentStart,
                    forMainFrameOnly: true
                )
                webView.configuration.userContentController.addUserScript(userScript)
            } catch {
                print("[WebView] Failed to load debug script: \(error.localizedDescription)")
            }
        }

        // disable double tap zoom
        let script = """
            var meta = document.createElement('meta');
            meta.name = 'viewport';
            meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
            document.head.appendChild(meta);
        """
        let scriptInjection = WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        webView.configuration.userContentController.addUserScript(scriptInjection)

        // load custom script
        do {
            let customScript = try WebView.loadJSFile(named: "custom")
            let userScript = WKUserScript(
                source: customScript,
                injectionTime: .atDocumentStart,
                forMainFrameOnly: false
            )
            webView.configuration.userContentController.addUserScript(userScript)
        } catch {
            print("[WebView] Failed to load custom script: \(error.localizedDescription)")
        }

        // load url
        webView.load(URLRequest(url: url))

        // Add gesture recognizers
        let rightSwipeGesture = UISwipeGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleRightSwipe(_:)))
        rightSwipeGesture.direction = .right
        webView.addGestureRecognizer(rightSwipeGesture)

        let leftSwipeGesture = UISwipeGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLeftSwipe(_:)))
        leftSwipeGesture.direction = .left
        webView.addGestureRecognizer(leftSwipeGesture)

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        print("updateUIView: \(request.url?.absoluteString ?? "")")
        uiView.load(request)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(navigationError: $navigationError)
    }

    class Coordinator: NSObject, UIScrollViewDelegate, WKNavigationDelegate {
        @Binding var navigationError: Error?

        init(navigationError: Binding<Error?>) {
            _navigationError = navigationError
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            return nil
        }

        @objc func handleRightSwipe(_ gesture: UISwipeGestureRecognizer) {
            if let webView = gesture.view as? WKWebView, webView.canGoBack {
                webView.goBack()
            }
        }

        @objc func handleLeftSwipe(_ gesture: UISwipeGestureRecognizer) {
            if let webView = gesture.view as? WKWebView, webView.canGoForward {
                webView.goForward()
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            navigationError = nil
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            navigationError = error
            print("[WebView] Navigation failed: \(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            navigationError = error
            print("[WebView] Provisional navigation failed: \(error.localizedDescription)")
        }
    }
}


extension WebView {
    static func loadJSFile(named filename: String) throws -> String {
        guard let path = Bundle.main.path(forResource: filename, ofType: "js") else {
            throw JSLoadError.fileNotFound(filename)
        }

        do {
            return try String(contentsOfFile: path, encoding: .utf8)
        } catch {
            throw JSLoadError.readFailed(filename, error)
        }
    }
}
