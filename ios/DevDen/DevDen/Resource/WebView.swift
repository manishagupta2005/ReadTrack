//
//  WebView.swift
//  DevDen
//
//  Created by Manisha on 07/03/26.
//

import SwiftUI
import SafariServices

struct WebView: UIViewControllerRepresentable {
    
    var url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
