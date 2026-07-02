//
//  SavedRecordingsView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct SavedRecordingsView: View {
    //Date
    @Binding var savedDate : Date
    @Binding var leadingSpacing: CGFloat
    var body: some View{
        
        VStack{
            HStack{
                Text("Sep 26, 12:34 PM")
                    .font(.system(size: 14, weight:.light))
                Spacer()
            }
            HStack{
                Text("Title")
                    .font(.system(size: 20,weight: .bold))
                Spacer()
            }
            HStack{
                RoundedRectangle(cornerRadius: 20)
                    .frame(width: 100, height: 40)
                    .foregroundColor(.gray.opacity(0.2))
                    .shadow(radius: 5)
                    .overlay{
                        HStack{
                            Image(systemName: "play.fill")
                            Text("Time")
                        }
                    }
                Spacer()
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "text.page")
                    }
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "pencil.and.outline")
                    }
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "paperplane")
                    }
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "ellipsis")
                    }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom,20)
        Divider()
            .padding(.horizontal, 20)
    }
}

#Preview {
    SavedRecordingsView(savedDate: .constant(Date()), leadingSpacing: .constant(20))
}
