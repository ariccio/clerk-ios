//
//  WrappingHStack.swift
//  Clerk
//
//  Created by Mike Pitre on 5/29/25.
//

#if os(iOS)

import SwiftUI

struct WrappingHStack: Layout {
    var alignment: Alignment
    var spacing: CGFloat
    var lineSpacing: CGFloat

    init(alignment: Alignment = .center, spacing: CGFloat = 8, lineSpacing: CGFloat = 8) {
        self.alignment = alignment
        self.spacing = spacing
        self.lineSpacing = lineSpacing
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows: [RowData] = calculateRows(proposal: proposal, subviews: subviews)

        let maxWidth: CGFloat = rows.map { (rowData: RowData) -> CGFloat in rowData.width }.max() ?? 0
        let totalHeight: CGFloat = rows.enumerated().reduce(0) { (result: CGFloat, row: (offset: Int, element: RowData)) -> CGFloat in
            let (index, rowData): (Int, RowData) = row
            return result + rowData.height + (index > 0 ? lineSpacing : 0)
        }

        return CGSize(width: maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows: [RowData] = calculateRows(proposal: proposal, subviews: subviews)
        var currentY: CGFloat = bounds.minY

        for row: RowData in rows {
            let rowBounds: CGRect = CGRect(
                x: bounds.minX,
                y: currentY,
                width: bounds.width,
                height: row.height
            )

            placeRow(row: row, in: rowBounds, alignment: alignment)
            currentY += row.height + lineSpacing
        }
    }

    private func calculateRows(proposal: ProposedViewSize, subviews: Subviews) -> [RowData] {
        let availableWidth: CGFloat = proposal.width ?? .infinity
        var rows: [RowData] = []
        var currentRow: [SubviewData] = []
        var currentRowWidth: CGFloat = 0

        for subview: LayoutSubview in subviews {
            let subviewSize: CGSize = subview.sizeThatFits(.unspecified)
            let subviewWidth: CGFloat = subviewSize.width
            let requiredWidth: CGFloat = currentRowWidth + (currentRow.isEmpty ? 0 : spacing) + subviewWidth

            if requiredWidth <= availableWidth || currentRow.isEmpty {
                // Add to current row
                if !currentRow.isEmpty {
                    currentRowWidth += spacing
                }
                currentRow.append(SubviewData(subview: subview, size: subviewSize))
                currentRowWidth += subviewWidth
            } else {
                // Start new row
                if !currentRow.isEmpty {
                    rows.append(RowData(subviews: currentRow, width: currentRowWidth))
                }
                currentRow = [SubviewData(subview: subview, size: subviewSize)]
                currentRowWidth = subviewWidth
            }
        }

        // Add the last row
        if !currentRow.isEmpty {
            rows.append(RowData(subviews: currentRow, width: currentRowWidth))
        }

        return rows
    }

    private func placeRow(row: RowData, in bounds: CGRect, alignment: Alignment) {
        let rowHeight: CGFloat = row.height

        // Calculate horizontal alignment
        let totalRowWidth: CGFloat = row.width
        let startX: CGFloat
        switch alignment.horizontal {
        case .leading:
            startX = bounds.minX
        case .trailing:
            startX = bounds.maxX - totalRowWidth
        default:  // center
            startX = bounds.minX + (bounds.width - totalRowWidth) / 2
        }

        var currentX: CGFloat = startX

        for subviewData: SubviewData in row.subviews {
            let subview: LayoutSubview = subviewData.subview
            let size: CGSize = subviewData.size

            // Calculate vertical alignment
            let yPosition: CGFloat
            switch alignment.vertical {
            case .top:
                yPosition = bounds.minY
            case .bottom:
                yPosition = bounds.minY + rowHeight - size.height
            default:  // center
                yPosition = bounds.minY + (rowHeight - size.height) / 2
            }

            let position: CGPoint = CGPoint(x: currentX, y: yPosition)
            subview.place(at: position, proposal: ProposedViewSize(size))

            currentX += size.width + spacing
        }
    }
}

// Helper structures
private struct SubviewData {
    let subview: LayoutSubview
    let size: CGSize
}

private struct RowData {
    let subviews: [SubviewData]
    let width: CGFloat

    var height: CGFloat {
        subviews.map { $0.size.height }.max() ?? 0
    }
}

#endif
