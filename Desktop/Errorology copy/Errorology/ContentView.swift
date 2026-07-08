//
//  ContentView.swift
//  Errorology
//
//  Created by Manisha on 11/06/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userData = UserData()
    @State private var showingInfo = false
    @State private var showingScanner = false
    @State private var scannerDetent: PresentationDetent = .height(240)
    @State private var scannedErrorToOpen: ErrorItem? = nil
    
    var body: some View {
        TabView {
            NavigationStack {
                VStack(alignment: .leading, spacing: 4) {
                    
                    // Subtitle
                    CategoryListView()
                }
                .navigationTitle("Learn")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        HStack(spacing: 16) {
                            Button {
                                showingScanner = true
                            } label: {
                                Image(systemName: "plus")
                                    .foregroundColor(.primary)
                                    .font(.body.weight(.semibold))
                            }
                            
                            Button {
                                showingInfo = true
                            } label: {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                }
                .navigationDestination(item: $scannedErrorToOpen) { error in
                    ErrorDetailView(error: error, fromScanner: true)
                }
            }
            .tabItem {
                Label("Learn", systemImage: "book.fill")
            }
            NavigationStack {
                VStack(alignment: .leading, spacing: 4) {
                    
                    QuizHomeView()
                }
                .navigationTitle("Quiz")
                .navigationBarTitleDisplayMode(.large)
            }
            .tabItem {
                Label("Quiz", systemImage: "brain.head.profile.fill")
            }
        }
        .environmentObject(userData)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingInfo) {
            AppInfoSheet()
        }
        .sheet(isPresented: $showingScanner, onDismiss: { scannerDetent = .height(240) }) {
            ScannerSheetView(selectedDetent: $scannerDetent, scannedErrorToOpen: $scannedErrorToOpen)
                .environmentObject(userData)
                .presentationDetents([.height(240), .medium, .large], selection: $scannerDetent)
                .presentationDragIndicator(.visible)
                .presentationBackground(.regularMaterial)
        }
    }
}

