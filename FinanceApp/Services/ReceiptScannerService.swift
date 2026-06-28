//
//  ReceiptScannerService.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// ReceiptScannerService.swift
// Uses Vision's text recognition to pull raw lines off a receipt photo,
// then a lightweight heuristic parser turns "name ... number" lines into
// BillLineItem guesses. This is explicitly a *guess* — every result is
// handed to an editable review screen, never auto-accepted. Real receipts
// are messy (faded thermal print, weird fonts), so this is "auto-fill you
// can fix," not magic.

import Foundation
import Vision
import UIKit

@Observable
class ReceiptScannerService {

    enum ScanError: Error {
        case noTextFound
        case imageProcessingFailed
    }

    // Runs Vision OCR on the image and returns best-guess line items.
    // Always returns whatever it can parse — partial results are still
    // useful, since the user reviews and fixes everything afterward.
    func scan(_ image: UIImage) async throws -> [BillLineItem] {
        guard let cgImage = image.cgImage else {
            throw ScanError.imageProcessingFailed
        }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        try handler.perform([request])

        guard let observations = request.results, !observations.isEmpty else {
            throw ScanError.noTextFound
        }

        let lines = observations.compactMap { $0.topCandidates(1).first?.string }
        return parseLineItems(from: lines)
    }

    // MARK: - Heuristic parsing
    // Receipts vary wildly, so this looks for the most common shape:
    // a line containing both words and a trailing number, e.g.
    // "Nasi Goreng         45.000" or "Es Teh Manis 15000".
    // Lines that don't match this shape (headers, totals, addresses)
    // are silently skipped — better to miss a row than invent a wrong one.
    private func parseLineItems(from lines: [String]) -> [BillLineItem] {
        var items: [BillLineItem] = []

        for rawLine in lines {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            guard !line.isEmpty else { continue }

            // Skip obvious non-item lines by keyword, case-insensitive.
            let skipKeywords = ["total", "subtotal", "tax", "pajak", "service",
                                 "change", "kembali", "cash", "tunai", "diskon",
                                 "discount", "thank you", "terima kasih"]
            let lowerLine = line.lowercased()
            if skipKeywords.contains(where: { lowerLine.contains($0) }) {
                continue
            }

            guard let amount = extractTrailingAmount(from: line) else { continue }

            let name = stripTrailingAmount(amount.matchedText, from: line)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            // Skip if what's left isn't a plausible item name (too short,
            // or entirely numeric — likely a quantity or date, not a name).
            guard name.count >= 2, name.rangeOfCharacter(from: .letters) != nil else { continue }

            items.append(BillLineItem(name: name, amount: amount.value, assignedTo: []))
        }

        return items
    }

    private struct AmountMatch {
        let value: Int
        let matchedText: String
    }

    // Finds a trailing number in the line, handling common receipt formats:
    // "45.000", "45,000", "45000" — with optional currency prefix like "Rp".
    private func extractTrailingAmount(from line: String) -> AmountMatch? {
        let pattern = #"(?:Rp\.?\s?)?([\d]{1,3}(?:[.,]\d{3})*|\d+)\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }

        let range = NSRange(line.startIndex..., in: line)
        guard let match = regex.firstMatch(in: line, range: range),
              let numberRange = Range(match.range(at: 1), in: line) else { return nil }

        let numberText = String(line[numberRange])
        let digitsOnly = numberText.filter { $0.isNumber }
        guard let value = Int(digitsOnly), value > 0 else { return nil }

        let fullMatchRange = Range(match.range, in: line)!
        return AmountMatch(value: value, matchedText: String(line[fullMatchRange]))
    }

    private func stripTrailingAmount(_ matchedText: String, from line: String) -> String {
        guard let range = line.range(of: matchedText, options: .backwards) else { return line }
        return String(line[..<range.lowerBound])
    }
}