import SwiftUI

struct ElementsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Callback when a shape is selected
    var onShapeSelected: ((ShapeType) -> Void)?
    
    @State private var selectedCategory: ElementCategory = .basicShapes
    
    enum ElementCategory: String, CaseIterable {
        case basicShapes = "Basic Shapes"
        case dataStructures = "Data Structures"
    }
    
    let columns = [
        GridItem(.adaptive(minimum: 80, maximum: 120), spacing: 20)
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Category Filter
                Picker("Category", selection: $selectedCategory) {
                    ForEach(ElementCategory.allCases, id: \.self) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 10)
                
                ScrollView {
                    if selectedCategory == .basicShapes {
                        basicShapesGrid
                    } else {
                        dataStructuresGrid
                    }
                }
            }
            .navigationTitle("Elements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .cancel) {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
        .presentationDragIndicator(.hidden)
    }
    
    @ViewBuilder
    private var basicShapesGrid: some View {
        LazyVGrid(columns: columns, spacing: 20) {
            ForEach(basicShapes) { item in
                Button {
                    onShapeSelected?(item.type)
                    dismiss()
                } label: {
                    VStack(spacing: 12) {
                        item.view
                            .frame(width: 50, height: 50)
                            .foregroundColor(.accentColor)
                        
                        Text(item.name)
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(12)
                }
            }
        }
        .padding()
    }
    
    @ViewBuilder
    private var dataStructuresGrid: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 50)
            Image(systemName: "hammer.fill")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("Data Structures coming soon...")
                .foregroundColor(.secondary)
                .font(.subheadline)
            Spacer()
        }
        .padding()
    }
    
    // Helper model for basic shapes
    private struct BasicShapeItem: Identifiable {
        let id = UUID()
        let name: String
        let type: ShapeType
        let view: AnyView
    }
    
    private var basicShapes: [BasicShapeItem] {
        [
            BasicShapeItem(
                name: "Rectangle",
                type: .rectangle,
                view: AnyView(RoundedRectangle(cornerRadius: 8).strokeBorder(lineWidth: 2))
            ),
            BasicShapeItem(
                name: "Circle",
                type: .circle,
                view: AnyView(Circle().strokeBorder(lineWidth: 2))
            ),
            BasicShapeItem(
                name: "Triangle",
                type: .triangle,
                view: AnyView(TriangleShape().stroke(lineWidth: 2))
            ),
            BasicShapeItem(
                name: "Diamond",
                type: .diamond,
                view: AnyView(DiamondShape().stroke(lineWidth: 2))
            )
        ]
    }
}

#Preview {
    ElementsSheetView()
}
