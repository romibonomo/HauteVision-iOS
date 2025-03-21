import SwiftUI

struct GenerateAccessCodeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: AdminViewModel
    @State private var isGenerating = false
    @State private var errorMessage: String?
    
    var onCodeGenerated: (String) -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "key.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                    .padding()
                
                Text("Generate Access Code")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("This will create a unique access code that you can share with your patient. They will use this code to register in the app.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding()
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding()
                }
                
                Button {
                    generateCode()
                } label: {
                    HStack {
                        if isGenerating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Generate Code")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(isGenerating)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Generate Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func generateCode() {
        isGenerating = true
        errorMessage = nil
        
        Task {
            do {
                let code = try await viewModel.generateAccessCode()
                isGenerating = false
                onCodeGenerated(code)
            } catch {
                print("DEBUG: Error generating access code: \(error.localizedDescription)")
                isGenerating = false
                errorMessage = error.localizedDescription
            }
        }
    }
} 