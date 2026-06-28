// ReceiptScanView.swift
// Entry point: choose camera or photo library, run OCR, then hand the
// (editable, never-final) results to the review screen.

import SwiftUI

struct ReceiptScanView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var capturedImage: UIImage?
    @State private var isScanning = false
    @State private var scanError: String?
    @State private var scannedItems: [BillLineItem] = []
    @State private var showReview = false

    private let scanner = ReceiptScannerService()

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 56))
                .foregroundStyle(Color.financeAccent)

            Text("Scan a receipt")
                .font(.title2)
                .fontWeight(.semibold)

            Text("We'll read the items off your receipt. You can fix anything before splitting.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            if isScanning {
                ProgressView("Reading receipt...")
                    .padding()
            } else {
                VStack(spacing: 12) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Take a photo", systemImage: "camera.fill")
                            .font(.body).fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.financeAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Button {
                        showLibrary = true
                    } label: {
                        Label("Choose from library", systemImage: "photo.on.rectangle")
                            .font(.body).fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    NavigationLink {
                        BillSplitView()
                    } label: {
                        Text("Skip — enter manually")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal)
            }

            if let scanError {
                Text(scanError)
                    .font(.caption)
                    .foregroundStyle(Color.financeDanger)
                    .padding(.horizontal, 32)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.bottom, 32)
        .navigationTitle("Split a bill")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button { dismiss() } label: { Image(systemName: "xmark") }
                    .accessibilityLabel("Cancel")
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            ReceiptImagePicker(source: .camera) { image in
                capturedImage = image
                runScan(on: image)
            }
        }
        .sheet(isPresented: $showLibrary) {
            ReceiptImagePicker(source: .photoLibrary) { image in
                capturedImage = image
                runScan(on: image)
            }
        }
        .navigationDestination(isPresented: $showReview) {
            BillSplitReviewView(scannedItems: scannedItems, receiptImage: capturedImage)
        }
    }

    private func runScan(on image: UIImage) {
        isScanning = true
        scanError = nil

        Task {
            do {
                let items = try await scanner.scan(image)
                await MainActor.run {
                    isScanning = false
                    if items.isEmpty {
                        scanError = "Couldn't find any items — try a clearer photo, or enter them manually."
                    } else {
                        scannedItems = items
                        showReview = true
                    }
                }
            } catch {
                await MainActor.run {
                    isScanning = false
                    scanError = "Couldn't read that receipt — try again, or enter items manually."
                }
            }
        }
    }
}
