//
//  ProfileUploadView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI
import PhotosUI

struct ProfileUploadView: View {
    @Bindable var appState: AppState
    let onComplete: (ScoutingResponse) -> Void
    let onBack: () -> Void
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var isLoading = false
    @State private var isLoadingImage = false
    @State private var showError = false
    @State private var displayImage: UIImage?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Vibrant background
                LinearGradient.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Navigation bar
                    HStack {
                        Button(action: onBack) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.appSecondary)
                                .frame(width: 44, height: 44)
                        }
                        Spacer()
                        Text("Upload Profile")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color.appSecondary)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 12)
                    
                    // Main content area (flexible)
                    VStack(spacing: 16) {
                        // Header - compact with accent
                        VStack(spacing: 6) {
                            Text("Scouting & Strategy")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.appSecondary, Color.appPrimary],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Upload your date's profile screenshot")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.appSecondary.opacity(0.6))
                        }
                        .padding(.top, 8)
                        
                        // Image preview - adaptive height with enhanced styling
                        ZStack {
                            if isLoadingImage {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.appPrimary.opacity(0.08), Color.accentViolet.opacity(0.05)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        VStack(spacing: 12) {
                                            ProgressView()
                                                .scaleEffect(1.3)
                                                .tint(Color.accentCoral)
                                            Text("Loading...")
                                                .font(.system(size: 13, weight: .medium))
                                                .foregroundStyle(Color.appSecondary.opacity(0.6))
                                        }
                                    )
                            } else if let image = displayImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.appPrimary.opacity(0.5), Color.accentCoral.opacity(0.3)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 3
                                            )
                                    )
                            } else {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.appPrimary.opacity(0.06), Color.accentViolet.opacity(0.04)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.appPrimary.opacity(0.25), Color.accentCoral.opacity(0.15)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                style: StrokeStyle(lineWidth: 2, dash: [8])
                                            )
                                    )
                                    .overlay(
                                        VStack(spacing: 12) {
                                            ZStack {
                                                Circle()
                                                    .fill(Color.appPrimary.opacity(0.1))
                                                    .frame(width: 70, height: 70)
                                                Image(systemName: "photo.on.rectangle.angled")
                                                    .font(.system(size: 32))
                                                    .foregroundStyle(Color.appPrimary.opacity(0.5))
                                            }
                                            Text("Tap button below to select")
                                                .font(.system(size: 13, weight: .medium))
                                                .foregroundStyle(Color.appSecondary.opacity(0.5))
                                        }
                                    )
                            }
                        }
                        .frame(maxWidth: min(geometry.size.width - 48, 300))
                        .frame(maxHeight: geometry.size.height * 0.45)
                        .shadow(color: displayImage != nil ? Color.accentCoral.opacity(0.2) : .clear, radius: 20, x: 0, y: 10)
                    }
                    .frame(maxHeight: .infinity)
                    
                    // Bottom section - fixed with enhanced styling
                    VStack(spacing: 12) {
                        // Privacy note with icon background
                        HStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color.successGreen.opacity(0.15))
                                    .frame(width: 24, height: 24)
                                Image(systemName: "lock.shield.fill")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Color.successGreen)
                            }
                            Text("Images processed securely")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.appSecondary.opacity(0.5))
                        }
                        
                        // Upload button with gradient
                        PhotosPicker(
                            selection: $selectedItem,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {
                            HStack(spacing: 10) {
                                if isLoadingImage {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: displayImage == nil ? "photo.badge.plus" : "arrow.triangle.2.circlepath")
                                        .font(.system(size: 17, weight: .semibold))
                                }
                                Text(isLoadingImage ? "Loading..." : (displayImage == nil ? "Select Screenshot" : "Change Screenshot"))
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(LinearGradient.primaryGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .shadow(color: Color.appPrimary.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .disabled(isLoading || isLoadingImage)
                        
                        // Analyze button with coral accent
                        if displayImage != nil && !isLoadingImage {
                            Button(action: analyzeProfile) {
                                HStack(spacing: 10) {
                                    if isLoading {
                                        ProgressView()
                                            .tint(Color.accentCoral)
                                    } else {
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 17, weight: .semibold))
                                            .symbolEffect(.variableColor.iterative.reversing)
                                    }
                                    Text(isLoading ? "Analyzing..." : "Get First Date Strategy")
                                        .font(.system(size: 16, weight: .bold))
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(LinearGradient.coralGradient)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .shadow(color: Color.accentCoral.opacity(0.35), radius: 10, x: 0, y: 5)
                            }
                            .disabled(isLoading)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.9).combined(with: .opacity),
                                removal: .opacity
                            ))
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, geometry.safeAreaInsets.bottom > 0 ? 16 : 24)
                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: displayImage != nil)
                }
            }
        }
        .onChange(of: selectedItem) { oldValue, newValue in
            if newValue != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    loadImage(from: newValue)
                }
            }
        }
        .alert("Analysis Failed", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Using sample data for demonstration.")
        }
    }
    
    private func loadImage(from item: PhotosPickerItem?) {
        guard let item = item else { return }
        
        print("[ProfileUpload] Starting image load...")
        isLoadingImage = true
        
        Task {
            do {
                print("[ProfileUpload] Loading transferable data...")
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    print("[ProfileUpload] ERROR: No data returned")
                    await MainActor.run { isLoadingImage = false }
                    return
                }
                
                print("[ProfileUpload] Data loaded: \(data.count) bytes")
                
                await Task.detached(priority: .userInitiated) {
                    guard let originalImage = UIImage(data: data) else {
                        print("[ProfileUpload] ERROR: Failed to create UIImage")
                        await MainActor.run { isLoadingImage = false }
                        return
                    }
                    
                    print("[ProfileUpload] Original image size: \(originalImage.size)")
                    
                    let downsizedImage = await self.downsizeImage(originalImage, maxDimension: 800)
                    print("[ProfileUpload] Downsized image size: \(downsizedImage.size)")
                    
                    await MainActor.run {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            self.displayImage = downsizedImage
                            self.appState.profileImage = originalImage
                        }
                        self.isLoadingImage = false
                        print("[ProfileUpload] Image loaded successfully")
                    }
                }.value
            } catch {
                print("[ProfileUpload] ERROR: \(error.localizedDescription)")
                await MainActor.run {
                    isLoadingImage = false
                }
            }
        }
    }
    
    private func downsizeImage(_ image: UIImage, maxDimension: CGFloat) async -> UIImage {
        let size = image.size
        guard size.width > maxDimension || size.height > maxDimension else {
            return image
        }
        
        let ratio = min(maxDimension / size.width, maxDimension / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
    
    private func analyzeProfile() {
        guard let image = appState.profileImage else { return }
        
        print("[ProfileUpload] Analyze button tapped")
        isLoading = true
        
        Task {
            let response = await APIService.shared.uploadProfile(image: image)
            
            await MainActor.run {
                isLoading = false
                print("[ProfileUpload] Analysis complete, navigating to strategy")
                onComplete(response)
            }
        }
    }
}

#Preview {
    ProfileUploadView(
        appState: AppState(),
        onComplete: { _ in },
        onBack: {}
    )
}
