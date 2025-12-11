//
//  AnamWebView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI
import WebKit

struct AnamWebView: UIViewRepresentable {
    let dateName: String
    let dateBackground: String
    let userName: String
    let userBackground: String
    let onTranscriptUpdate: (String) -> Void
    let onConnectionEstablished: () -> Void
    let onError: (String) -> Void
    
    func makeCoordinator() -> Coordinator {
        Coordinator(
            onTranscriptUpdate: onTranscriptUpdate,
            onConnectionEstablished: onConnectionEstablished,
            onError: onError
        )
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences = preferences
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // Add script message handlers
        configuration.userContentController.add(context.coordinator, name: "transcriptHandler")
        configuration.userContentController.add(context.coordinator, name: "statusHandler")
        configuration.userContentController.add(context.coordinator, name: "errorHandler")
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        
        // Load the HTML content
        let html = generateHTML()
        webView.loadHTMLString(html, baseURL: URL(string: "https://anam.ai"))
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {}
    
    private func generateHTML() -> String {
        let systemPrompt = AnamConfig.generateSystemPrompt(
            dateName: dateName,
            dateBackground: dateBackground,
            userName: userName,
            userBackground: userBackground
        )
        
        // Escape for JavaScript string
        let escapedPrompt = systemPrompt
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "")
            .replacingOccurrences(of: "'", with: "\\'")
        
        let escapedDateName = dateName
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "'", with: "\\'")
        
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
            <title>DatePrep</title>
            <style>
                * { margin: 0; padding: 0; box-sizing: border-box; }
                html, body {
                    width: 100%;
                    height: 100%;
                    background: #000;
                    overflow: hidden;
                }
                #video-container {
                    width: 100%;
                    height: 100%;
                    position: relative;
                }
                #anamVideo {
                    width: 100%;
                    height: 100%;
                    object-fit: cover;
                }
                #loading {
                    position: absolute;
                    top: 50%;
                    left: 50%;
                    transform: translate(-50%, -50%);
                    color: white;
                    font-family: -apple-system, BlinkMacSystemFont, sans-serif;
                    text-align: center;
                    z-index: 10;
                }
                .spinner {
                    width: 50px;
                    height: 50px;
                    border: 4px solid rgba(255,255,255,0.3);
                    border-top-color: #4650B1;
                    border-radius: 50%;
                    animation: spin 1s linear infinite;
                    margin: 0 auto 20px;
                }
                @keyframes spin {
                    to { transform: rotate(360deg); }
                }
                #loading p {
                    font-size: 16px;
                    margin-top: 10px;
                }
                #loading .substatus {
                    font-size: 12px;
                    color: rgba(255,255,255,0.6);
                    margin-top: 8px;
                }
                .hidden { display: none !important; }
            </style>
        </head>
        <body>
            <div id="video-container">
                <video id="anamVideo" autoplay playsinline></video>
                <audio id="anamAudio" autoplay></audio>
            </div>
            <div id="loading">
                <div class="spinner"></div>
                <p>Connecting to \(escapedDateName)...</p>
                <p class="substatus" id="substatus">Loading SDK...</p>
            </div>
            
            <script src="https://unpkg.com/@anam-ai/js-sdk@latest/dist/umd/anam.js"></script>
            <script>
                const API_KEY = "\(AnamConfig.apiKey)";
                const PERSONA_CONFIG = {
                    name: "\(escapedDateName)",
                    avatarId: "\(AnamConfig.defaultAvatarId)",
                    voiceId: "\(AnamConfig.defaultVoiceId)",
                    llmId: "\(AnamConfig.defaultLlmId)",
                    systemPrompt: "\(escapedPrompt)"
                };
                
                let transcript = "";
                let anamClient = null;
                
                function updateStatus(msg) {
                    const el = document.getElementById('substatus');
                    if (el) el.textContent = msg;
                    console.log('[Anam]', msg);
                }
                
                function sendToSwift(handler, message) {
                    if (window.webkit && window.webkit.messageHandlers[handler]) {
                        window.webkit.messageHandlers[handler].postMessage(message);
                    }
                }
                
                async function initAnam() {
                    try {
                        updateStatus('Initializing client...');
                        
                        // Check if SDK loaded
                        if (!window.anam) {
                            throw new Error('Anam SDK not loaded');
                        }
                        
                        updateStatus('Creating client...');
                        
                        // Create client with API key (for development)
                        const { unsafe_createClientWithApiKey } = window.anam;
                        anamClient = unsafe_createClientWithApiKey(API_KEY, PERSONA_CONFIG);
                        
                        // Add event listeners
                        anamClient.addListener('VIDEO_PLAY_STARTED', () => {
                            updateStatus('Connected!');
                            document.getElementById('loading').classList.add('hidden');
                            sendToSwift('statusHandler', 'connected');
                        });
                        
                        anamClient.addListener('CONNECTION_ESTABLISHED', () => {
                            updateStatus('Connection established');
                        });
                        
                        anamClient.addListener('CONNECTION_CLOSED', () => {
                            console.log('[Anam] Connection closed');
                            sendToSwift('statusHandler', 'disconnected');
                        });
                        
                        anamClient.addListener('MESSAGE_HISTORY_UPDATED', (messages) => {
                            // Build transcript from message history
                            transcript = messages.map(msg => {
                                const role = msg.role === 'user' ? 'You' : '\(escapedDateName)';
                                return role + ': ' + msg.content;
                            }).join('\\n\\n');
                            sendToSwift('transcriptHandler', transcript);
                        });
                        
                        anamClient.addListener('MESSAGE_STREAM_EVENT_RECEIVED', (event) => {
                            // Real-time transcription updates - send each message to Swift
                            const role = event.role === 'user' ? 'You' : '\(escapedDateName)';
                            const logMsg = '[Stream] ' + role + ': ' + event.content;
                            console.log(logMsg);
                            
                            // Update transcript with streaming content
                            if (event.content && event.content.trim()) {
                                sendToSwift('transcriptHandler', transcript + '\\n' + role + ': ' + event.content);
                            }
                        });
                        
                        anamClient.addListener('ERROR', (error) => {
                            console.error('[Anam] Error:', error);
                            sendToSwift('errorHandler', error.message || 'Unknown error');
                        });
                        
                        updateStatus('Starting stream...');
                        
                        // Start streaming to video and audio elements
                        await anamClient.streamToVideoAndAudioElements('anamVideo', 'anamAudio');
                        
                    } catch (error) {
                        console.error('[Anam] Init error:', error);
                        updateStatus('Error: ' + error.message);
                        sendToSwift('errorHandler', error.message || 'Failed to initialize');
                    }
                }
                
                // Expose functions to Swift
                window.stopAnam = function() {
                    if (anamClient) {
                        anamClient.stopStreaming();
                    }
                };
                
                window.getTranscript = function() {
                    return transcript;
                };
                
                // Start when SDK is ready
                if (document.readyState === 'complete') {
                    setTimeout(initAnam, 100);
                } else {
                    window.addEventListener('load', () => setTimeout(initAnam, 100));
                }
            </script>
        </body>
        </html>
        """
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler, WKUIDelegate {
        let onTranscriptUpdate: (String) -> Void
        let onConnectionEstablished: () -> Void
        let onError: (String) -> Void
        
        init(
            onTranscriptUpdate: @escaping (String) -> Void,
            onConnectionEstablished: @escaping () -> Void,
            onError: @escaping (String) -> Void
        ) {
            self.onTranscriptUpdate = onTranscriptUpdate
            self.onConnectionEstablished = onConnectionEstablished
            self.onError = onError
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            DispatchQueue.main.async { [self] in
                switch message.name {
                case "transcriptHandler":
                    if let transcript = message.body as? String {
                        print("\n[AnamWebView] ===== TRANSCRIPT RECEIVED FROM JS =====")
                        print("[AnamWebView] Length: \(transcript.count) characters")
                        print("[AnamWebView] Content:\n\(transcript)")
                        print("[AnamWebView] =========================================\n")
                        onTranscriptUpdate(transcript)
                    }
                case "statusHandler":
                    if let status = message.body as? String {
                        print("[AnamWebView] Status received: \(status)")
                        if status == "connected" {
                            onConnectionEstablished()
                        }
                    }
                case "errorHandler":
                    if let error = message.body as? String {
                        print("[AnamWebView] Error received: \(error)")
                        onError(error)
                    }
                default:
                    break
                }
            }
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("[AnamWebView] Page loaded")
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("[AnamWebView] Navigation failed: \(error.localizedDescription)")
            onError(error.localizedDescription)
        }
        
        // Grant media permissions
        func webView(_ webView: WKWebView, decideMediaCapturePermissionsFor origin: WKSecurityOrigin, initiatedBy frame: WKFrameInfo, type: WKMediaCaptureType) async -> WKPermissionDecision {
            return .grant
        }
    }
}

