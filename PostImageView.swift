//
//  PostImageView.swift
//  MetalFirebaseApp
//
//  Created by Takayuki Sakamoto on 2026/08/07.
//

import SwiftUI
import Kingfisher
import AVFoundation
import UIKit

struct PostImageView: View {
    
    // MARK: - Properties
    
    @State private var videoThumbnail: UIImage?
    let post: Post
    let namespace: Namespace.ID
    let isSource: Bool
    let contentMode: SwiftUI.ContentMode
    let size: CGSize?
    let useMatchedGeometry: Bool
    
    // MARK: - Body
    
    var body: some View {
        
        Group {
            if post.mediaType == "video" {
                
                if let videoThumbnail {
                    Image(uiImage: videoThumbnail)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                } else {
                    ZStack {
                        Color.black
                        ProgressView()
                            .tint(.white)
                    }
                }
                
            } else {
                
                KFImage(URL(string: post.imageUrl))
                    .placeholder {
                        ProgressView()
                    }
                    .cancelOnDisappear(true)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            }
        }
        .frame(
            width: size?.width,
            height: size?.height
        )
        .modifier(
            MatchedGeometryModifier(
                postID: post.id,
                namespace: namespace,
                isSource: isSource,
                enabled: useMatchedGeometry
            )
        )
        .clipped()
        .task(id: post.videoUrl) {
            await loadVideoThumbnail()
        }
    }
    
    private func loadVideoThumbnail() async {
        
        guard post.mediaType == "video",
              let videoUrl = post.videoUrl,
              let url = URL(string: videoUrl) else {
            return
        }
        
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 600, height: 600)
        
        do {
            let (cgImage, _) = try await generator.image(
                at: CMTime(seconds: 0.1, preferredTimescale: 600)
            )
            
            videoThumbnail = UIImage(cgImage: cgImage)
            
        } catch {
            print("Video thumbnail error:", error.localizedDescription)
        }
    }
    
    private struct MatchedGeometryModifier: ViewModifier {
        
        let postID: String
        let namespace: Namespace.ID
        let isSource: Bool
        let enabled: Bool
        
        func body(content: Content) -> some View {
            if enabled {
                content
                    .matchedGeometryEffect(
                        id: postID,
                        in: namespace,
                        isSource: isSource
                    )
            } else {
                content
            }
        }
    }
}


#Preview {

    @Previewable @Namespace var namespace

    let post = Post(
        id: "preview",
        imageUrl: "",
        videoUrl: nil,
        videoPath: nil,
        mediaType: "image",
        userId: "",
        userName: "Preview",
        imagePath: "",
        caption: "Preview Caption",
        filterName: "Normal",
        createdAt: Date(),
        likedBy: [],
        commentCount: 0
    )

    PostImageView(
        post: post,
        namespace: namespace,
        isSource: true,
        contentMode: .fill,
        size: CGSize(width: 120, height: 120),
        useMatchedGeometry: true
    )
}
