//
//  PostRow.swift
//  MetalFirebaseApp
//
//  Created by Takayuki Sakamoto on 2026/05/03.
//

import SwiftUI
import FirebaseAuth
import Kingfisher
import AVKit

struct PostRow: View {
    let post: Post
    let user: User?
    
    let onDelete: () -> Void
    let onTap: () -> Void
    let onLike: () -> Void
    let onComment: () -> Void
    let onProfileTap: () -> Void
    
    let namespace: Namespace.ID
    let isSource: Bool
    
    @State private var showAlert = false
    
    @State private var animateLike = false
    @State private var showBigHeart = false
    
    var body: some View {
        
        let isLiked = post.likedBy.contains(Auth.auth().currentUser?.uid ?? "")

        VStack(alignment: .leading, spacing: 8) {
            Button {
                onProfileTap()
            } label: {
                HStack(spacing: 8) {
                    ProfileImageView(
                        imageURL: user?.profileImageURL,
                        selectedImage: nil,
                        displayName: user?.displayName ?? post.userName
                    )
                    .frame(width: 36, height: 36)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        
                        Text(user?.displayName ?? post.userName)
                            .font(.headline)
                        
                        Text(post.createdAt.relativeString())
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .buttonStyle(.plain)
            
            ZStack {
                
                if post.mediaType == "video",
                   let videoUrl = post.videoUrl,
                   let url = URL(string: videoUrl) {
                    
                    VideoPlayer(player: AVPlayer(url: url))
                        .frame(maxWidth: .infinity)
                        .aspectRatio(9 / 16, contentMode: .fit)
                        .background(Color.black)
                    
                } else {
                    
                    PostImageView(
                        post: post,
                        namespace: namespace,
                        isSource: isSource,
                        contentMode: .fit,
                        size: nil,
                        useMatchedGeometry: true
                    )
                }
                
                // 中央ハート❤️
                if showBigHeart {
                    Image(systemName: "heart.fill")
                        .font(.system(size:80))
                        .foregroundColor(.white.opacity(0.9))
                        .shadow(radius: 10)
                }
            }
            
            if !post.caption.isEmpty {
                Text(post.caption)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
            }
            
            HStack {
                Button {
                    onLike()
                    
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                    
                    animateLike = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        animateLike = false
                    }
                    
                } label: {
                    // いいね処理
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                        .foregroundColor(isLiked ? .red : .gray)
                        .scaleEffect(animateLike ? 1.5 : 1.0)
                        .animation(
                            .spring(response: 0.25, dampingFraction: 0.5),
                            value: animateLike
                        )
                        
                }

                Text("\(post.likedBy.count)")
                    .font(.caption)
                
                HStack(spacing: 4) {
                    
                    Button {
                        onComment()
                    } label: {
                        Image(systemName: "message")
                    }
                    
                    Text("\(post.commentCount)")
                        .font(.caption)
                }
                
                Spacer()
                
                if post.userId == Auth.auth().currentUser?.uid {
                    Button("削除", role: .destructive) {
                        showAlert = true
                    }
                    .foregroundColor(.red)
                }
            }
            
        }
        .padding(.horizontal)
        
        .alert("削除しますか？", isPresented: $showAlert) {
            Button("削除", role:  .destructive) {
                onDelete()
            }
            Button("キャンセル", role: .cancel) {}
        }
        
        .onTapGesture(count: 2) {
            
            onLike()
            
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                showBigHeart = true
            }
            
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation {
                    showBigHeart = false
                }
            }
        }
        
        .onTapGesture {
            onTap()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        
    }
}


/*
#Preview {
    PostRow()
}
*/
