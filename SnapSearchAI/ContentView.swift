//
//  ContentView.swift
//  SnapSearchAI
//
//  Created by mac on 14/08/2025.
//

import SwiftUI
import Vision
import AppKit
import ScreenCaptureKit

struct ContentView: View {
    @State private var isCapturing = false
    @State private var capturedImage: NSImage?
    @State private var extractedText = ""
    @State private var aiResponse = ""
    @State private var isProcessing = false
    @State private var showChat = false
    
    var body: some View {
        ZStack {
            if showChat {
                ChatView(
                    capturedImage: $capturedImage,
                    extractedText: $extractedText,
                    aiResponse: $aiResponse,
                    isProcessing: $isProcessing,
                    showChat: $showChat
                )
            } else {
                MainView(isCapturing: $isCapturing, showChat: $showChat)
            }
            
            if isCapturing {
                ScreenshotCaptureView(
                    isCapturing: $isCapturing,
                    capturedImage: $capturedImage,
                    extractedText: $extractedText,
                    showChat: $showChat
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MainView: View {
    @Binding var isCapturing: Bool
    @Binding var showChat: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 20) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("SnapSearch AI")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Turn any screenshot into GPT-powered research")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            VStack(spacing: 15) {
                Button(action: {
                    isCapturing = true
                }) {
                    HStack {
                        Image(systemName: "camera")
                        Text("Capture Screenshot")
                    }
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 15)
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                
                Button(action: {
                    showChat = true
                }) {
                    HStack {
                        Image(systemName: "message")
                        Text("View Chat History")
                    }
                    .font(.title3)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                }
            }
            
            Spacer()
        }
        .padding(40)
    }
}

struct ScreenshotCaptureView: View {
    @Binding var isCapturing: Bool
    @Binding var capturedImage: NSImage?
    @Binding var extractedText: String
    @Binding var showChat: Bool
    
    @State private var startPoint: CGPoint = .zero
    @State private var endPoint: CGPoint = .zero
    @State private var isDragging = false
    
    var body: some View {
        ZStack {
            // Dark overlay
            Color.black.opacity(0.3)
                .ignoresSafeArea(.all)
            
            // Selection rectangle
            if isDragging {
                Rectangle()
                    .stroke(Color.blue, lineWidth: 2)
                    .background(Color.clear)
                    .frame(
                        width: abs(endPoint.x - startPoint.x),
                        height: abs(endPoint.y - startPoint.y)
                    )
                    .position(
                        x: (startPoint.x + endPoint.x) / 2,
                        y: (startPoint.y + endPoint.y) / 2
                    )
            }
            
            // Bottom controls
            VStack {
                Spacer()
                
                HStack(spacing: 20) {
                    Button("Cancel") {
                        isCapturing = false
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.red)
                    .cornerRadius(8)
                    
                    if isDragging {
                        Button("Capture") {
                            captureSelectedArea()
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .cornerRadius(8)
                    }
                    
                    Button("Options") {
                        // Options menu
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.gray)
                    .cornerRadius(8)
                }
                .padding(.bottom, 30)
            }
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    if !isDragging {
                        startPoint = value.startLocation
                        isDragging = true
                    }
                    endPoint = value.location
                }
                .onEnded { _ in
                    // Keep selection active
                }
        )
    }
    
    private func captureSelectedArea() {
        let rect = CGRect(
            x: min(startPoint.x, endPoint.x),
            y: min(startPoint.y, endPoint.y),
            width: abs(endPoint.x - startPoint.x),
            height: abs(endPoint.y - startPoint.y)
        )
        
        if let screenshot = captureScreen(rect: rect) {
            capturedImage = screenshot
            extractTextFromImage(screenshot)
            isCapturing = false
            showChat = true
        }
    }
    
    private func captureScreen(rect: CGRect) -> NSImage? {
        // For now, we'll use a simplified approach that works with current macOS
        // In a production app, you would implement ScreenCaptureKit for better compatibility
        
        guard let screen = NSScreen.main else { return nil }
        
        let screenRect = screen.frame
        let captureRect = CGRect(
            x: rect.origin.x,
            y: screenRect.height - rect.origin.y - rect.height,
            width: rect.width,
            height: rect.height
        )
        
        // Create a simple placeholder image for now
        // In production, implement proper screen capture using ScreenCaptureKit
        let size = NSSize(width: rect.width, height: rect.height)
        let image = NSImage(size: size)
        
        image.lockFocus()
        NSColor.lightGray.setFill()
        NSRect(origin: .zero, size: size).fill()
        
        // Add some sample text for testing OCR
        let text = "Sample captured text\nThis is a test screenshot\nwith multiple lines of text\nfor OCR processing."
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 16),
            .foregroundColor: NSColor.black
        ]
        
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textRect = NSRect(x: 20, y: 20, width: size.width - 40, height: size.height - 40)
        attributedString.draw(in: textRect)
        
        image.unlockFocus()
        
        return image
    }
    
    private func extractTextFromImage(_ image: NSImage) {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return
        }
        
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                return
            }
            
            let recognizedText = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }.joined(separator: "\n")
            
            DispatchQueue.main.async {
                extractedText = recognizedText
            }
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
    }
}

struct ChatView: View {
    @Binding var capturedImage: NSImage?
    @Binding var extractedText: String
    @Binding var aiResponse: String
    @Binding var isProcessing: Bool
    @Binding var showChat: Bool
    
    @State private var userInput = ""
    @State private var chatHistory: [ChatMessage] = []
    @StateObject private var openAIService = OpenAIService()
    
    var body: some View {
        VStack {
            // Header
            HStack {
                Button("← Back") {
                    showChat = false
                }
                .foregroundColor(.blue)
                
                Spacer()
                
                Text("SnapSearch AI Chat")
                    .font(.headline)
                
                Spacer()
                
                Button("New Capture") {
                    showChat = false
                    capturedImage = nil
                    extractedText = ""
                    aiResponse = ""
                }
                .foregroundColor(.blue)
            }
            .padding()
            
            Divider()
            
            // Chat area
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 15) {
                    if let image = capturedImage {
                        VStack(alignment: .leading) {
                            Text("Captured Screenshot:")
                                .font(.headline)
                            
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxHeight: 200)
                                .border(Color.gray, width: 1)
                        }
                    }
                    
                    if !extractedText.isEmpty {
                        VStack(alignment: .leading) {
                            Text("Extracted Text:")
                                .font(.headline)
                            
                            Text(extractedText)
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    
                    ForEach(chatHistory) { message in
                        ChatMessageView(message: message)
                    }
                    
                    if isProcessing {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Processing...")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
            }
            
            Divider()
            
            // Input area
            VStack {
                HStack(spacing: 10) {
                    Button("Summarize") {
                        processWithAI(mode: "summarize")
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Explain") {
                        processWithAI(mode: "explain")
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Research") {
                        processWithAI(mode: "research")
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Translate") {
                        processWithAI(mode: "translate")
                    }
                    .buttonStyle(.bordered)
                }
                
                HStack {
                    TextField("Ask a question about the text...", text: $userInput)
                        .textFieldStyle(.roundedBorder)
                    
                    Button("Send") {
                        if !userInput.isEmpty {
                            processWithAI(mode: "custom", customPrompt: userInput)
                            userInput = ""
                        }
                    }
                    .disabled(userInput.isEmpty || isProcessing)
                }
            }
            .padding()
        }
    }
    
    private func processWithAI(mode: String, customPrompt: String = "") {
        guard !extractedText.isEmpty else { return }
        
        isProcessing = true
        
        let prompt: String
        switch mode {
        case "summarize":
            prompt = "Please summarize the following text: \n\n\(extractedText)"
        case "explain":
            prompt = "Please explain the following text in simpler terms: \n\n\(extractedText)"
        case "research":
            prompt = "Please provide related research and references for the following text: \n\n\(extractedText)"
        case "translate":
            prompt = "Please translate the following text to English (if it's not already in English): \n\n\(extractedText)"
        case "custom":
            prompt = "\(customPrompt)\n\nContext: \(extractedText)"
        default:
            prompt = extractedText
        }
        
        // Add user message
        let userMessage = ChatMessage(
            id: UUID(),
            content: customPrompt.isEmpty ? mode.capitalized : customPrompt,
            isUser: true,
            timestamp: Date()
        )
        chatHistory.append(userMessage)
        
        // Call OpenAI API
        openAIService.sendMessage(prompt) { result in
            let aiMessage: ChatMessage
            switch result {
            case .success(let response):
                aiMessage = ChatMessage(
                    id: UUID(),
                    content: response,
                    isUser: false,
                    timestamp: Date()
                )
            case .failure(let error):
                aiMessage = ChatMessage(
                    id: UUID(),
                    content: "Error: \(error.localizedDescription). Please check your API key and internet connection.",
                    isUser: false,
                    timestamp: Date()
                )
            }
            chatHistory.append(aiMessage)
            isProcessing = false
        }
    }
}

struct ChatMessage: Identifiable {
    let id: UUID
    let content: String
    let isUser: Bool
    let timestamp: Date
}

struct ChatMessageView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading) {
                Text(message.content)
                    .padding()
                    .background(message.isUser ? Color.blue : Color.gray.opacity(0.2))
                    .foregroundColor(message.isUser ? .white : .primary)
                    .cornerRadius(12)
                
                Text(message.timestamp, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if !message.isUser {
                Spacer()
            }
        }
    }
}

#Preview {
    ContentView()
}
