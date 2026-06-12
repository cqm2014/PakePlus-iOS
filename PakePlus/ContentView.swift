//
//  ContentView.swift
//  PakePlus
//
//  Created by Song on 2025/3/29.
//

import SwiftUI

struct ContentView: View {
    private let urlString = "https://juejin.cn/"
    @State private var navigationError: Error?

    var body: some View {
        Group {
            if let url = URL(string: urlString) {
                ZStack {
                    WebView(url: url, navigationError: $navigationError)
                        .ignoresSafeArea()

                    if let error = navigationError {
                        NavigationErrorView(
                            errorMessage: error.localizedDescription,
                            retryAction: { navigationError = nil }
                        )
                    }
                }
            } else {
                InvalidURLView(urlString: urlString)
            }
        }
    }
}

struct NavigationErrorView: View {
    let errorMessage: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text("Failed to load page")
                .font(.headline)
            Text(errorMessage)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Retry", action: retryAction)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

struct InvalidURLView: View {
    let urlString: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            Text("Invalid URL")
                .font(.headline)
            Text(urlString)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ContentView()
}
